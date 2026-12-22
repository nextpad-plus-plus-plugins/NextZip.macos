/*
 * NextZipPrefs.h — user settings shared by both shells (bead nppmac-87w).
 *
 * Stored in NSUserDefaults of whichever process hosts the controller (the
 * plugin writes into Nextpad++'s domain, the app into its own) under
 * "NextZip.*" keys. Read through these accessors only, so both shells agree on
 * defaults. Edited by +[NextZipDialogs runPreferences].
 */
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Posted (main thread) after the Preferences dialog saved; controllers
/// rebuild their listing (metadata filter) on it.
extern NSString* const NextZipPrefsDidChangeNotification;

@interface NextZipPrefs : NSObject

/// Hide Finder's metadata noise (__MACOSX/, ._* AppleDouble files) in archive
/// listings. Default YES. Extraction still writes them.
+ (BOOL)hideMacMetadata;
+ (void)setHideMacMetadata:(BOOL)v;

/// Default overwrite mode for extraction: 0 overwrite, 1 skip existing,
/// 2 auto-rename. Default 0 (matches 7-Zip's dialog default).
+ (int)overwriteMode;
+ (void)setOverwriteMode:(int)v;

/// Compression level for the quick "Add to <name>.<fmt>" actions (0/1/3/5/7/9).
/// Default 5.
+ (int)quickAddLevel;
+ (void)setQuickAddLevel:(int)v;

/// UI language override: nil/"auto" follows the host (plugin) or the system
/// (app); otherwise a language file stem such as "chinese". Takes effect at
/// the next launch.
+ (nullable NSString*)languageOverride;
+ (void)setLanguageOverride:(nullable NSString*)stem;

/// Folder pane: list only archives and the folders that contain one
/// (default NO). Remembered across launches.
+ (BOOL)fsArchivesOnly;
+ (void)setFsArchivesOnly:(BOOL)v;

@end

NS_ASSUME_NONNULL_END
