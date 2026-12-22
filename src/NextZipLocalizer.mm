#import "NextZipLocalizer.h"

static NSDictionary<NSNumber*, NSString*>* gEnglish;
static NSDictionary<NSNumber*, NSString*>* gOverlay;
static NSString* gLanguage = @"english";
static NSString* gDirectory;

// ── minimal reader for <Item id="…" name="…"/> rows ─────────────────────────
@interface _NZLangParser : NSObject <NSXMLParserDelegate>
@property (nonatomic, strong) NSMutableDictionary<NSNumber*, NSString*>* items;
@end
@implementation _NZLangParser
- (void)parser:(NSXMLParser*)p didStartElement:(NSString*)el namespaceURI:(NSString*)ns
  qualifiedName:(NSString*)qn attributes:(NSDictionary<NSString*,NSString*>*)attrs {
	if (![el isEqualToString:@"Item"]) return;
	NSString* idStr = attrs[@"id"]; NSString* name = attrs[@"name"];
	if (!idStr.length || name == nil) return;
	self.items[@(idStr.integerValue)] = name;
}
@end

static NSDictionary<NSNumber*, NSString*>* nzParseFile(NSString* path) {
	NSData* data = [NSData dataWithContentsOfFile:path];
	if (!data) return nil;
	_NZLangParser* d = [_NZLangParser new];
	d.items = [NSMutableDictionary dictionary];
	NSXMLParser* p = [[NSXMLParser alloc] initWithData:data];
	p.delegate = d;
	if (![p parse]) { NSLog(@"[NextZip] l10n: cannot parse %@: %@", path, p.parserError); return nil; }
	return d.items;
}

NSString* NZ(NZStr id) { return [NextZipLocalizer stringForId:id]; }

NSString* NZF(NZStr id, ...) {
	va_list ap; va_start(ap, id);
	NSString* s = [[NSString alloc] initWithFormat:NZ(id) arguments:ap];
	va_end(ap);
	return s;
}

@implementation NextZipLocalizer

+ (NSString*)loadFromDirectory:(NSString*)dir language:(NSString*)stem {
	gDirectory = dir;
	NSDictionary* en = nzParseFile([dir stringByAppendingPathComponent:@"english.xml"]);
	if (en) gEnglish = en;
	gOverlay = nil; gLanguage = @"english";
	if (stem.length && ![stem.lowercaseString isEqualToString:@"english"]) {
		NSString* file = nzLanguageFile(dir, stem);
		NSDictionary* ov = file ? nzParseFile(file) : nil;
		if (ov.count) { gOverlay = ov; gLanguage = file.lastPathComponent.stringByDeletingPathExtension; }
	}
	return gLanguage;
}

// Nextpad++ language stems that NextZip ships under a different file name. The
// host stores its stem lowercased ("chinesesimplified"), so compare that way.
static NSString* nzStemAlias(NSString* stem) {
	NSString* low = stem.lowercaseString;
	if ([low isEqualToString:@"chinesesimplified"]) return @"chinese";
	return stem;
}

// <dir>/<stem>.xml, matched case-insensitively ("taiwanesemandarin" finds
// taiwaneseMandarin.xml). nil when no such file.
static NSString* nzLanguageFile(NSString* dir, NSString* stem) {
	NSFileManager* fm = [NSFileManager defaultManager];
	NSString* direct = [dir stringByAppendingPathComponent:[stem stringByAppendingPathExtension:@"xml"]];
	if ([fm fileExistsAtPath:direct]) return direct;
	NSString* want = [stem.lowercaseString stringByAppendingPathExtension:@"xml"];
	for (NSString* f in [fm contentsOfDirectoryAtPath:dir error:nil])
		if ([f.lowercaseString isEqualToString:want]) return [dir stringByAppendingPathComponent:f];
	return nil;
}

+ (NSString*)hostLanguageStem {
	NSString* s = [[NSUserDefaults standardUserDefaults] stringForKey:@"language"];
	return s.length ? nzStemAlias(s) : @"english";
}

+ (NSString*)systemLanguageStemInDirectory:(NSString*)dir {
	// BCP-47 prefix → language file stem (resources/localization/*.xml).
	static NSArray<NSArray<NSString*>*>* map;
	static dispatch_once_t once;
	dispatch_once(&once, ^{
		map = @[ @[@"zh", @"chinese"],
		         @[@"pt-BR", @"brazilian_portuguese"], @[@"pt", @"portuguese"],
		         @[@"de", @"german"], @[@"fr", @"french"], @[@"es", @"spanish"], @[@"it", @"italian"],
		         @[@"ja", @"japanese"], @[@"ko", @"korean"], @[@"ru", @"russian"], @[@"uk", @"ukrainian"],
		         @[@"nl", @"dutch"], @[@"pl", @"polish"], @[@"tr", @"turkish"], @[@"cs", @"czech"],
		         @[@"sv", @"swedish"], @[@"da", @"danish"], @[@"fi", @"finnish"], @[@"nb", @"norwegian"],
		         @[@"hu", @"hungarian"], @[@"el", @"greek"], @[@"he", @"hebrew"], @[@"ar", @"arabic"],
		         @[@"vi", @"vietnamese"], @[@"th", @"thai"], @[@"id", @"indonesian"], @[@"ro", @"romanian"],
		         @[@"en", @"english"] ];
	});
	for (NSString* lang in [NSLocale preferredLanguages]) {
		for (NSArray<NSString*>* pair in map) {
			if ([lang hasPrefix:pair[0]]) {
				NSString* stem = pair[1];
				if ([stem isEqualToString:@"english"]) return stem;
				if (nzLanguageFile(dir, stem)) return stem;
				break;   // known language but no file: try the next preferred language
			}
		}
	}
	return @"english";
}

+ (NSString*)currentLanguage { return gLanguage; }
+ (NSString*)directory { return gDirectory; }

+ (NSArray<NSArray<NSString*>*>*)availableLanguages {
	NSMutableArray* out = [NSMutableArray array];
	if (!gDirectory) return out;
	NSRegularExpression* rx = [NSRegularExpression regularExpressionWithPattern:@"Native-Langue name=\"([^\"]+)\"" options:0 error:nil];
	NSArray* files = [[[NSFileManager defaultManager] contentsOfDirectoryAtPath:gDirectory error:nil]
	                  sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)];
	for (NSString* f in files) {
		if (![f.pathExtension isEqualToString:@"xml"]) continue;
		NSString* stem = f.stringByDeletingPathExtension;
		NSString* head = [[NSString alloc] initWithData:[[NSFileHandle fileHandleForReadingAtPath:[gDirectory stringByAppendingPathComponent:f]] readDataOfLength:2000]
		                                       encoding:NSUTF8StringEncoding] ?: @"";
		NSTextCheckingResult* m = [rx firstMatchInString:head options:0 range:NSMakeRange(0, head.length)];
		NSString* name = m ? [head substringWithRange:[m rangeAtIndex:1]] : stem;
		NSArray* pair = @[stem, name];
		if ([stem isEqualToString:@"english"]) [out insertObject:pair atIndex:0]; else [out addObject:pair];
	}
	return out;
}

+ (NSString*)stringForId:(NSInteger)id {
	NSString* s = gOverlay[@(id)];
	if (!s) s = gEnglish[@(id)];
	return s ?: [NSString stringWithFormat:@"#%ld", (long)id];
}

+ (NSArray<NSNumber*>*)allIds {
	return [gEnglish.allKeys sortedArrayUsingSelector:@selector(compare:)];
}

@end
