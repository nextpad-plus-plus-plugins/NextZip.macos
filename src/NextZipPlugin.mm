/*
 * NextZipPlugin.mm — Nextpad++ macOS plugin shell for NextZip.
 *
 * One of two shells over the shared NextZipController (the other is the
 * standalone NextZip.app). This shell owns the NppData, implements the
 * NextZipHost bridge (open-in-editor via NPPM_DOOPEN, current-file via
 * NPPM_GETFULLCURRENTPATH, the dock panel register/show/hide), and wires
 * NPPN_FILESAVED → save-back-into-archive.
 *
 * NextZip 2026 (GPL). Engine: 7-Zip (LGPL + unRAR restriction).
 */
#include "NppPluginInterfaceMac.h"
#include "Scintilla.h"
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
#include <os/log.h>
#include "NextZipController.h"
#include "NextZipHost.h"
#include "NextZipLocalizer.h"
#include "NextZipPrefs.h"

static const char* PLUGIN_NAME = "NextZip";
static const int   NB_FUNC = 6;
static FuncItem    funcItem[NB_FUNC];
static NppData     nppData;

// NPPM_DMM_SETPANELINFO (host ≥ 1.1.0) — not yet present in this repo's
// bundled NppPluginInterfaceMac.h; local copy matches the host header. On
// older hosts the message returns 0 and is simply ignored.
#ifndef NPPM_DMM_SETPANELINFO
typedef struct NppPanelInfo {
	const char *moduleName;   /* plugin folder/module name */
	int32_t     cmdIndex;     /* FuncItem index of the show/toggle command */
} NppPanelInfo;
#define NPPM_DMM_SETPANELINFO (NPPMSG + 505)
#endif

// ── host bridge: routes the controller's host calls to Nextpad++ ────────────────
@interface NextZipPluginHost : NSObject <NextZipHost>
@property (nonatomic, weak) NextZipController* controller;
@property (nonatomic)       void*             panelHandle;   // NPPM_DMM_REGISTERPANEL handle
@property (nonatomic)       BOOL              panelVisible;
- (void)togglePanel;
@end

@implementation NextZipPluginHost

// NPPM_DOOPEN dereferences the path on a later runloop turn, so it MUST be the
// controller's stable map pointer, not an autoreleased -UTF8String buffer.
- (void)nextZipOpenExtractedFile:(NSString*)displayPath stablePath:(const char*)stablePath {
	(void)displayPath;
	nppData._sendMessage(nppData._nppHandle, NPPM_DOOPEN, 0, (intptr_t)stablePath);
}

- (NSString*)nextZipCurrentFilePath {
	char path[4096]; path[0] = 0;
	nppData._sendMessage(nppData._nppHandle, NPPM_GETFULLCURRENTPATH, sizeof(path), (intptr_t)path);
	return path[0] ? [NSString stringWithUTF8String:path] : nil;
}

- (void)_registerIfNeeded {
	if (self.panelHandle) return;
	NSView* v = [self.controller panelView];
	if (v)   // host strong-retains the view
		self.panelHandle = (void*)nppData._sendMessage(nppData._nppHandle,
			NPPM_DMM_REGISTERPANEL, (uintptr_t)v, (intptr_t)"NextZip");
	if (self.panelHandle) {
		// Declare restore metadata so a panel visible at quit reopens at the
		// next launch via "Show NextZip Archive Manager" (cmdIndex 0 — a
		// plain toggle, no side effects).
		NppPanelInfo info;
		info.moduleName = "NextZip";
		info.cmdIndex   = 0;
		nppData._sendMessage(nppData._nppHandle, NPPM_DMM_SETPANELINFO,
			(uintptr_t)self.panelHandle, (intptr_t)&info);
	}
}

- (void)nextZipRevealPanel {
	[self _registerIfNeeded];
	if (self.panelHandle) nppData._sendMessage(nppData._nppHandle, NPPM_DMM_SHOWPANEL, (uintptr_t)self.panelHandle, 0);
	self.panelVisible = YES;
}

- (void)togglePanel {
	[self _registerIfNeeded];
	self.panelVisible = !self.panelVisible;
	if (self.panelHandle)
		nppData._sendMessage(nppData._nppHandle,
			self.panelVisible ? NPPM_DMM_SHOWPANEL : NPPM_DMM_HIDEPANEL,
			(uintptr_t)self.panelHandle, 0);
}
@end

static NextZipController* g_controller = nil;
static NextZipPluginHost* g_host       = nil;

static NextZipController* controller() {
	if (!g_controller) {
		g_controller = [[NextZipController alloc] init];
		g_host = [NextZipPluginHost new];
		g_host.controller = g_controller;
		g_controller.host = g_host;
		// Same Tahoe Liquid Glass capsule toolbar as the standalone app (macOS 26+;
		// falls back to textured buttons on older macOS). Set before -panelView.
		g_controller.usesGlassToolbars = YES;
	}
	return g_controller;
}

// ── menu commands ─────────────────────────────────────────────────────────────
static void cmdShowPanel()    { (void)controller(); [g_host togglePanel]; }
static void cmdOpenArchive()  { [controller() showOpenPanel]; }
static void cmdOpenCurrent()  { [controller() openCurrentEditorFile]; }
static void cmdAbout()        { [controller() showAbout]; }
static void cmdPrefs()        { [controller() showPreferences]; }

// ── exports ───────────────────────────────────────────────────────────────────
// The plugin's own folder (…/plugins/NextZip), located from this dylib's path:
// a dylib loaded into the host has no NSBundle of its own.
static NSString* pluginDirectory() {
	Dl_info info;
	if (dladdr((void*)&setInfo, &info) && info.dli_fname)
		return [[NSString stringWithUTF8String:info.dli_fname] stringByDeletingLastPathComponent];
	return nil;
}

extern "C" NPP_EXPORT void setInfo(NppData data) {
	nppData = data;
	// UI strings follow the host's language (its "language" default), from
	// <plugin dir>/localization/<stem>.xml over english.xml. Loaded before the
	// FuncItem names so the Plugins menu is translated too.
	NSString* dir = pluginDirectory();
	NSString* lang = @"english";
	if (dir) lang = [NextZipLocalizer loadFromDirectory:[dir stringByAppendingPathComponent:@"localization"]
	                                           language:[NextZipPrefs languageOverride] ?: [NextZipLocalizer hostLanguageStem]];
	os_log(OS_LOG_DEFAULT, "[NextZip] language: %{public}s (host says %{public}s, strings in %{public}s)",
	       lang.UTF8String, [NextZipLocalizer hostLanguageStem].UTF8String, (dir ?: @"?").UTF8String);
	strlcpy(funcItem[0]._itemName, NZ(NZS_PLUGIN_SHOW_PANEL).UTF8String,   NPP_MENU_ITEM_SIZE);
	funcItem[0]._pFunc = cmdShowPanel;   funcItem[0]._init2Check = false; funcItem[0]._pShKey = nullptr;
	strlcpy(funcItem[1]._itemName, NZ(NZS_MENU_OPEN_ARCHIVE).UTF8String,   NPP_MENU_ITEM_SIZE);
	funcItem[1]._pFunc = cmdOpenArchive; funcItem[1]._init2Check = false; funcItem[1]._pShKey = nullptr;
	strlcpy(funcItem[2]._itemName, NZ(NZS_PLUGIN_OPEN_CURRENT).UTF8String, NPP_MENU_ITEM_SIZE);
	funcItem[2]._pFunc = cmdOpenCurrent; funcItem[2]._init2Check = false; funcItem[2]._pShKey = nullptr;
	strlcpy(funcItem[3]._itemName, NZ(NZS_PLUGIN_PREFS).UTF8String,        NPP_MENU_ITEM_SIZE);
	funcItem[3]._pFunc = cmdPrefs;       funcItem[3]._init2Check = false; funcItem[3]._pShKey = nullptr;
	strlcpy(funcItem[4]._itemName, "—",                                    NPP_MENU_ITEM_SIZE);
	funcItem[4]._pFunc = nullptr;        funcItem[4]._init2Check = false; funcItem[4]._pShKey = nullptr;
	strlcpy(funcItem[5]._itemName, NZ(NZS_MENU_ABOUT).UTF8String,          NPP_MENU_ITEM_SIZE);
	funcItem[5]._pFunc = cmdAbout;       funcItem[5]._init2Check = false; funcItem[5]._pShKey = nullptr;
}

extern "C" NPP_EXPORT const char* getName() { return PLUGIN_NAME; }

extern "C" NPP_EXPORT FuncItem* getFuncsArray(int* nbF) { *nbF = NB_FUNC; return funcItem; }

// Toolbar button that toggles the panel. The host resolves the icon file in the
// plugin folder's resources/ (nzip.png, plus nzip_dark.png in dark mode) and
// re-resolves it on theme change; _cmdIDs exist only once the host has
// registered the FuncItems, hence NPPN_TBMODIFICATION.
static void registerToolbarIcon() {
	static bool done = false;
	if (done || funcItem[0]._cmdID == 0) return;
	nppData._sendMessage(nppData._nppHandle, NPPM_ADDTOOLBARICON_FORDARKMODE,
	                     (uintptr_t)funcItem[0]._cmdID, (intptr_t)"nzip.png");
	done = true;
}

extern "C" NPP_EXPORT void beNotified(SCNotification* n) {
	if (!n) return;
	if (n->nmhdr.code == NPPN_TBMODIFICATION) { registerToolbarIcon(); return; }
	if (n->nmhdr.code == NPPN_FILESAVED && g_controller) {
		// Map the saved buffer to its path; if it's a file we extracted from an
		// archive, write the edits back into the archive.
		char path[4096]; path[0] = 0;
		nppData._sendMessage(nppData._nppHandle, NPPM_GETFULLPATHFROMBUFFERID,
		                     (uintptr_t)n->nmhdr.idFrom, (intptr_t)path);
		if (path[0]) [g_controller handleFileSaved:[NSString stringWithUTF8String:path]];
	}
}

extern "C" NPP_EXPORT intptr_t messageProc(uint32_t, uintptr_t, intptr_t) { return 1; }
