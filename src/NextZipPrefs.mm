#import "NextZipPrefs.h"

NSString* const NextZipPrefsDidChangeNotification = @"NextZipPrefsDidChangeNotification";

static NSString* const kHideMacMetadata = @"NextZip.HideMacMetadata";
static NSString* const kOverwriteMode   = @"NextZip.OverwriteMode";
static NSString* const kQuickAddLevel   = @"NextZip.QuickAddLevel";
static NSString* const kLanguage        = @"NextZip.Language";

@implementation NextZipPrefs

+ (NSUserDefaults*)d { return [NSUserDefaults standardUserDefaults]; }

+ (BOOL)hideMacMetadata {
	id v = [[self d] objectForKey:kHideMacMetadata];
	return v ? [v boolValue] : YES;
}
+ (void)setHideMacMetadata:(BOOL)v { [[self d] setBool:v forKey:kHideMacMetadata]; }

+ (int)overwriteMode {
	int v = (int)[[self d] integerForKey:kOverwriteMode];
	return (v >= 0 && v <= 2) ? v : 0;
}
+ (void)setOverwriteMode:(int)v { [[self d] setInteger:v forKey:kOverwriteMode]; }

+ (int)quickAddLevel {
	id v = [[self d] objectForKey:kQuickAddLevel];
	int n = v ? [v intValue] : 5;
	return (n >= 0 && n <= 9) ? n : 5;
}
+ (void)setQuickAddLevel:(int)v { [[self d] setInteger:v forKey:kQuickAddLevel]; }

+ (BOOL)fsArchivesOnly { return [[self d] boolForKey:@"NextZip.FsArchivesOnly"]; }
+ (void)setFsArchivesOnly:(BOOL)v { [[self d] setBool:v forKey:@"NextZip.FsArchivesOnly"]; }

+ (NSString*)languageOverride {
	NSString* s = [[self d] stringForKey:kLanguage];
	return (s.length && ![s isEqualToString:@"auto"]) ? s : nil;
}
+ (void)setLanguageOverride:(NSString*)stem {
	if (stem.length && ![stem isEqualToString:@"auto"]) [[self d] setObject:stem forKey:kLanguage];
	else [[self d] removeObjectForKey:kLanguage];
}

@end
