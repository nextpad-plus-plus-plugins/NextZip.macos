#import "NextZipMenuBuilder.h"
#import "NextZipAppDelegate.h"
#import "NextZipLocalizer.h"

static NSMenuItem* addItem(NSMenu* m, NSString* title, SEL action,
                           NSString* key, NSEventModifierFlags mods, id target) {
	NSMenuItem* item = [[NSMenuItem alloc] initWithTitle:title action:action keyEquivalent:key];
	if (mods != 0) item.keyEquivalentModifierMask = mods;
	item.target = target;
	[m addItem:item];
	return item;
}

@implementation NextZipMenuBuilder

+ (NSMenu*)buildMainMenuForDelegate:(NextZipAppDelegate*)delegate {
	NSMenu* root = [[NSMenu alloc] initWithTitle:@""];
	[root addItem:[self _appMenuForDelegate:delegate]];
	[root addItem:[self _fileMenuForDelegate:delegate]];
	[root addItem:[self _editMenu]];
	[root addItem:[self _windowMenu]];
	[root addItem:[self _helpMenuForDelegate:delegate]];
	return root;
}

#pragma mark - Application menu

+ (NSMenuItem*)_appMenuForDelegate:(NextZipAppDelegate*)delegate {
	NSMenuItem* appMenuItem = [[NSMenuItem alloc] init];
	NSMenu* appMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_PRODUCT)];

	addItem(appMenu, NZ(NZS_MENU_ABOUT), @selector(orderFrontStandardAboutPanel:), @"", 0, NSApp);
	[appMenu addItem:[NSMenuItem separatorItem]];
	addItem(appMenu, NZ(NZS_MENU_SETTINGS), @selector(showPreferences:), @",", 0, delegate);
	[appMenu addItem:[NSMenuItem separatorItem]];

	NSMenuItem* services = [[NSMenuItem alloc] initWithTitle:NZ(NZS_MENU_SERVICES) action:nil keyEquivalent:@""];
	NSMenu* servicesMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_MENU_SERVICES)];
	services.submenu = servicesMenu;
	[NSApp setServicesMenu:servicesMenu];
	[appMenu addItem:services];
	[appMenu addItem:[NSMenuItem separatorItem]];

	addItem(appMenu, NZ(NZS_MENU_HIDE), @selector(hide:), @"h", 0, NSApp);
	addItem(appMenu, NZ(NZS_MENU_HIDE_OTHERS), @selector(hideOtherApplications:), @"h",
	        NSEventModifierFlagOption | NSEventModifierFlagCommand, NSApp);
	addItem(appMenu, NZ(NZS_MENU_SHOW_ALL), @selector(unhideAllApplications:), @"", 0, NSApp);
	[appMenu addItem:[NSMenuItem separatorItem]];
	addItem(appMenu, NZ(NZS_MENU_QUIT), @selector(terminate:), @"q", 0, NSApp);

	appMenuItem.submenu = appMenu;
	return appMenuItem;
}

#pragma mark - File menu

+ (NSMenuItem*)_fileMenuForDelegate:(NextZipAppDelegate*)delegate {
	NSMenuItem* fileMenuItem = [[NSMenuItem alloc] init];
	NSMenu* fileMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_MENU_FILE)];

	addItem(fileMenu, NZ(NZS_MENU_NEW_WINDOW), @selector(newWindow:), @"n", 0, delegate);
	addItem(fileMenu, NZ(NZS_MENU_OPEN_ARCHIVE), @selector(openArchive:), @"o", 0, delegate);

	NSMenuItem* openRecentItem = [[NSMenuItem alloc] initWithTitle:NZ(NZS_MENU_OPEN_RECENT) action:nil keyEquivalent:@""];
	NSMenu* openRecentMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_MENU_OPEN_RECENT)];
	openRecentMenu.delegate = delegate;
	openRecentMenu.autoenablesItems = NO;
	openRecentItem.submenu = openRecentMenu;
	[fileMenu addItem:openRecentItem];

	[fileMenu addItem:[NSMenuItem separatorItem]];
	addItem(fileMenu, NZ(NZS_MENU_CLOSE_WINDOW), @selector(performClose:), @"w", 0, nil);

	fileMenuItem.submenu = fileMenu;
	return fileMenuItem;
}

#pragma mark - Edit menu (standard, for text fields in dialogs)

+ (NSMenuItem*)_editMenu {
	NSMenuItem* editMenuItem = [[NSMenuItem alloc] init];
	NSMenu* editMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_MENU_EDIT)];

	addItem(editMenu, NZ(NZS_MENU_UNDO), @selector(undo:), @"z", 0, nil);
	addItem(editMenu, NZ(NZS_MENU_REDO), @selector(redo:), @"z",
	        NSEventModifierFlagCommand | NSEventModifierFlagShift, nil);
	[editMenu addItem:[NSMenuItem separatorItem]];
	addItem(editMenu, NZ(NZS_MENU_CUT), @selector(cut:), @"x", 0, nil);
	addItem(editMenu, NZ(NZS_MENU_COPY), @selector(copy:), @"c", 0, nil);
	addItem(editMenu, NZ(NZS_MENU_PASTE), @selector(paste:), @"v", 0, nil);
	addItem(editMenu, NZ(NZS_MENU_SELECT_ALL), @selector(selectAll:), @"a", 0, nil);

	editMenuItem.submenu = editMenu;
	return editMenuItem;
}

#pragma mark - Window menu

+ (NSMenuItem*)_windowMenu {
	NSMenuItem* windowMenuItem = [[NSMenuItem alloc] init];
	NSMenu* windowMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_MENU_WINDOW)];

	addItem(windowMenu, NZ(NZS_MENU_MINIMIZE), @selector(performMiniaturize:), @"m", 0, nil);
	addItem(windowMenu, NZ(NZS_MENU_ZOOM), @selector(performZoom:), @"", 0, nil);
	[windowMenu addItem:[NSMenuItem separatorItem]];
	addItem(windowMenu, NZ(NZS_MENU_BRING_FRONT), @selector(arrangeInFront:), @"", 0, NSApp);

	[NSApp setWindowsMenu:windowMenu];
	windowMenuItem.submenu = windowMenu;
	return windowMenuItem;
}

#pragma mark - Help menu

+ (NSMenuItem*)_helpMenuForDelegate:(NextZipAppDelegate*)delegate {
	NSMenuItem* helpMenuItem = [[NSMenuItem alloc] init];
	NSMenu* helpMenu = [[NSMenu alloc] initWithTitle:NZ(NZS_MENU_HELP)];

	addItem(helpMenu, NZ(NZS_MENU_GITHUB), @selector(showNextZipHelp:), @"", 0, delegate);

	[NSApp setHelpMenu:helpMenu];
	helpMenuItem.submenu = helpMenu;
	return helpMenuItem;
}

@end
