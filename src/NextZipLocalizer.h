/*
 * NextZipLocalizer.h — ID-keyed UI strings for both shells (bead nppmac-8sv).
 *
 * Mirrors Notepad++'s nativeLang model: resources/localization/english.xml is
 * the registry of every ID, resources/localization/<stem>.xml overlays
 * translations, and a missing ID falls back to English. Load once at startup (plugin: setInfo,
 * from the plugin folder, following the HOST's language; app: before the menu
 * bar is built, from Contents/Resources, following the system languages).
 */
#import <Foundation/Foundation.h>
#include "NextZipStrings.h"

NS_ASSUME_NONNULL_BEGIN

/// The string for an ID in the active language, else English, else "#id".
NSString* NZ(NZStr id);
/// NZ(id) used as an NSString format with the given arguments.
NSString* NZF(NZStr id, ...);

@interface NextZipLocalizer : NSObject

/// Load english.xml plus <stem>.xml from `dir`. Safe to call again (replaces).
/// Returns the stem actually in effect ("english" when the overlay is absent).
+ (NSString*)loadFromDirectory:(NSString*)dir language:(nullable NSString*)stem;

/// Nextpad++ stores its UI language stem in its own NSUserDefaults ("language",
/// e.g. "chineseSimplified"); the plugin runs in-process so it reads it there.
/// Host stems are mapped to NextZip's file names (chineseSimplified → chinese).
+ (NSString*)hostLanguageStem;

/// Map the user's preferred system languages to a language file stem (first
/// one whose file exists in `dir`), e.g. zh-Hans → chinese.
+ (NSString*)systemLanguageStemInDirectory:(NSString*)dir;

+ (NSString*)currentLanguage;
/// The directory the language files were loaded from (nil before loading).
+ (nullable NSString*)directory;
/// Stem → native display name (from each file's Native-Langue/@name) for every
/// language file in the loaded directory, English first.
+ (NSArray<NSArray<NSString*>*>*)availableLanguages;
+ (NSString*)stringForId:(NSInteger)id;
/// Every ID known to the English registry (for tests).
+ (NSArray<NSNumber*>*)allIds;

@end

NS_ASSUME_NONNULL_END
