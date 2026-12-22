/* test_l10n.mm — consistency of the ID-keyed language files (bead nppmac-8sv).
 *
 *   tests/build_test.sh test_l10n --run            (NZ_L10N_DIR defaults to resources/localization/)
 *
 * Checks: english.xml parses and covers every ID of the NZStr enum (parsed
 * from src/NextZipStrings.h); every translation file only uses registered IDs,
 * has no empty names, and keeps the same printf placeholders in the same order;
 * lookup falls back to English for a missing ID; the system-language mapper
 * returns a stem whose file exists.
 */
#import <Foundation/Foundation.h>
#import "../src/NextZipLocalizer.h"
#include <cstdio>

static int g_fail = 0;
#define CHECK(cond, ...) do { NSString* _m = (__VA_ARGS__); if (cond) printf("  ok   %s\n", _m.UTF8String); else { printf("  FAIL %s\n", _m.UTF8String); g_fail++; } } while (0)

static NSArray<NSString*>* placeholders(NSString* s) {
	static NSRegularExpression* rx;
	if (!rx) rx = [NSRegularExpression regularExpressionWithPattern:@"%[0-9.\\-]*(?:l{1,2}|z)?[@dusxX]" options:0 error:nil];
	NSMutableArray* out = [NSMutableArray array];
	for (NSTextCheckingResult* m in [rx matchesInString:s options:0 range:NSMakeRange(0, s.length)])
		[out addObject:[s substringWithRange:m.range]];
	return out;
}

int main(int argc, const char* argv[]) {
	@autoreleasepool {
		NSString* dir = [[NSProcessInfo processInfo] environment][@"NZ_L10N_DIR"] ?: @"resources/localization";
		NSString* hdr = [[NSProcessInfo processInfo] environment][@"NZ_STRINGS_H"] ?: @"src/NextZipStrings.h";

		// IDs declared in the enum.
		NSString* src = [NSString stringWithContentsOfFile:hdr encoding:NSUTF8StringEncoding error:nil];
		CHECK(src.length > 0, @"read src/NextZipStrings.h");
		NSRegularExpression* rx = [NSRegularExpression regularExpressionWithPattern:@"NZS_[A-Z0-9_]+\\s*=\\s*([0-9]+)" options:0 error:nil];
		NSMutableSet<NSNumber*>* enumIds = [NSMutableSet set];
		for (NSTextCheckingResult* m in [rx matchesInString:src options:0 range:NSMakeRange(0, src.length)])
			[enumIds addObject:@([[src substringWithRange:[m rangeAtIndex:1]] integerValue])];
		CHECK(enumIds.count > 100, [NSString stringWithFormat:@"enum declares %lu IDs", (unsigned long)enumIds.count]);

		// English registry.
		NSString* lang = [NextZipLocalizer loadFromDirectory:dir language:nil];
		CHECK([lang isEqualToString:@"english"], @"english.xml loads");
		NSArray<NSNumber*>* enIds = [NextZipLocalizer allIds];
		NSSet<NSNumber*>* enSet = [NSSet setWithArray:enIds];
		CHECK(enIds.count == enumIds.count && [enSet isEqualToSet:enumIds],
		      [NSString stringWithFormat:@"english.xml covers exactly the enum IDs (%lu vs %lu)", (unsigned long)enIds.count, (unsigned long)enumIds.count]);
		if (![enSet isEqualToSet:enumIds]) {
			NSMutableSet* a = [enumIds mutableCopy]; [a minusSet:enSet];
			NSMutableSet* b = [enSet mutableCopy];   [b minusSet:enumIds];
			printf("       missing in english.xml: %s\n       not in enum: %s\n", a.description.UTF8String, b.description.UTF8String);
		}
		NSMutableDictionary<NSNumber*, NSString*>* en = [NSMutableDictionary dictionary];
		for (NSNumber* i in enIds) en[i] = [NextZipLocalizer stringForId:i.integerValue];
		BOOL emptyEn = NO;
		for (NSNumber* i in enIds) if (en[i].length == 0) emptyEn = YES;
		CHECK(!emptyEn, @"no empty English strings");
		CHECK([[NextZipLocalizer stringForId:424242] isEqualToString:@"#424242"], @"unknown ID → '#id'");

		// Every other language file.
		NSArray<NSString*>* files = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:dir error:nil];
		for (NSString* f in files) {
			if (![f hasSuffix:@".xml"] || [f isEqualToString:@"english.xml"]) continue;
			NSString* stem = f.stringByDeletingPathExtension;
			printf("== %s\n", f.UTF8String);
			NSString* got = [NextZipLocalizer loadFromDirectory:dir language:stem];
			CHECK([got isEqualToString:stem], [NSString stringWithFormat:@"%@ loads as the active language", f]);
			NSUInteger translated = 0; BOOL stray = NO, empty = NO, badFmt = NO, same = 0;
			// Parse the overlay independently to find stray IDs (lookup hides them).
			NSData* data = [NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:f]];
			NSString* xml = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
			NSRegularExpression* irx = [NSRegularExpression regularExpressionWithPattern:@"<Item id=\"([0-9]+)\" name=\"([^\"]*)\"" options:0 error:nil];
			for (NSTextCheckingResult* m in [irx matchesInString:xml options:0 range:NSMakeRange(0, xml.length)]) {
				NSNumber* i = @([[xml substringWithRange:[m rangeAtIndex:1]] integerValue]);
				NSString* raw = [xml substringWithRange:[m rangeAtIndex:2]];
				translated++;
				if (!enSet.count || !en[i]) { stray = YES; printf("       stray id %ld\n", (long)i.integerValue); continue; }
				NSString* v = [NextZipLocalizer stringForId:i.integerValue];
				if (v.length == 0 || raw.length == 0) { empty = YES; printf("       empty id %ld\n", (long)i.integerValue); }
				if (![placeholders(v) isEqualToArray:placeholders(en[i])]) { badFmt = YES; printf("       placeholder mismatch id %ld: '%s' vs '%s'\n", (long)i.integerValue, v.UTF8String, en[i].UTF8String); }
			}
			CHECK(!stray, @"only registered IDs");
			CHECK(!empty, @"no empty translations");
			CHECK(!badFmt, @"printf placeholders match English");
			CHECK(translated == enIds.count, [NSString stringWithFormat:@"complete: %lu of %lu IDs translated", (unsigned long)translated, (unsigned long)enIds.count]);
			// Fallback: an ID present only in English must still resolve to English.
			CHECK([[NextZipLocalizer stringForId:1644] isEqualToString:@"NextZip"], @"product name passes through");
		}

		// Language mapping helper.
		NSString* sys = [NextZipLocalizer systemLanguageStemInDirectory:dir];
		CHECK([sys isEqualToString:@"english"] || [[NSFileManager defaultManager] fileExistsAtPath:[dir stringByAppendingPathComponent:[sys stringByAppendingPathExtension:@"xml"]]],
		      [NSString stringWithFormat:@"system language maps to an existing file (%@)", sys]);

		printf("%s (%d failures)\n", g_fail ? "FAILED" : "ALL OK", g_fail);
	}
	return g_fail ? 1 : 0;
}
