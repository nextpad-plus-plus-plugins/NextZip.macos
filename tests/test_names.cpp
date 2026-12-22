/* test_names.cpp — non-ASCII entry names must survive list + extract (GH #3).
 *
 * Finder's "Compress" (ditto -c -k) stores UTF-8 names but leaves zip flag
 * bit 11 clear; 7z.so then decodes them as UTF-8 only when its g_ForceToUTF8
 * global is set, which the engine now forces at load. Builds the fixture with
 * ditto at run time, so this is macOS-only (as is the engine).
 *
 * Build/run: tests/build_test.sh test_names --run   (7z.so via $NZ_ENGINE)
 */
#include "../src/SevenZipEngine.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <set>
#include <sys/stat.h>
#include <unistd.h>

static int g_fail = 0;
#define CHECK(cond, msg) do { if (cond) printf("  ok   %s\n", msg); else { printf("  FAIL %s\n", msg); g_fail++; } } while (0)

static bool writeFile(const std::string& p, const char* text) {
	FILE* f = fopen(p.c_str(), "wb"); if (!f) return false;
	fputs(text, f); fclose(f); return true;
}
static bool exists(const std::string& p) { struct stat st; return ::stat(p.c_str(), &st) == 0; }
static std::string readAll(const std::string& p) {
	FILE* f = fopen(p.c_str(), "rb"); if (!f) return "";
	char buf[256]; size_t n = fread(buf, 1, sizeof buf, f); fclose(f);
	return std::string(buf, n);
}

int main() {
	const char* engine = getenv("NZ_ENGINE");
	if (!engine) { printf("set NZ_ENGINE=/path/to/7z.so\n"); return 2; }

	char tmpl[] = "/tmp/nz_names_XXXXXX";
	std::string tmp = mkdtemp(tmpl);
	std::string src = tmp + "/src";
	mkdir(src.c_str(), 0755);
	mkdir((src + "/子目录").c_str(), 0755);
	const char* kDoc = "测试文档.txt";
	const char* kTwo = "中文名字 第二个.md";
	const char* kSub = "子目录/文件.txt";
	writeFile(src + "/" + kDoc, "doc");
	writeFile(src + "/" + kTwo, "two");
	writeFile(src + "/" + kSub, "sub");

	// ── 1. Finder-style zip (UTF-8 names, flag bit 11 clear) ────────────────
	std::string finderZip = tmp + "/finder.zip";
	std::string cmd = "cd '" + tmp + "' && ditto -c -k --sequesterRsrc --keepParent src '" + finderZip + "'";
	CHECK(system(cmd.c_str()) == 0, "ditto created the Finder-style fixture");

	NextZipEngine eng;
	eng.setEnginePath(engine);
	CHECK(eng.open(finderZip), "open finder.zip");
	std::set<std::string> names;
	for (const NZEntry& e : eng.entries()) names.insert(e.path);
	CHECK(names.count(std::string("src/") + kDoc) == 1,  "listed  src/测试文档.txt");
	CHECK(names.count(std::string("src/") + kTwo) == 1,  "listed  src/中文名字 第二个.md");
	CHECK(names.count(std::string("src/") + kSub) == 1,  "listed  src/子目录/文件.txt");
	bool mojibake = false;
	for (const std::string& n : names) if (n.find("\xC3\xA4\xC2\xB8") != std::string::npos) mojibake = true;  // "ä¸" = Latin-1 of E4 B8
	CHECK(!mojibake, "no Latin-1 mojibake in any entry");

	std::string out1 = tmp + "/out-finder";
	CHECK(eng.extract({}, out1), "extract finder.zip");
	CHECK(exists(out1 + "/src/" + kDoc) && readAll(out1 + "/src/" + kDoc) == "doc", "extracted src/测试文档.txt with content");
	CHECK(exists(out1 + "/src/" + kSub) && readAll(out1 + "/src/" + kSub) == "sub", "extracted src/子目录/文件.txt with content");

	// ── 2. Engine-made zip (7-Zip sets the UTF-8 flag) — regression guard ───
	std::string ourZip = tmp + "/ours.zip";
	NextZipEngine::CompressOptions opt; opt.format = "zip";
	NextZipEngine mk; mk.setEnginePath(engine);
	CHECK(mk.compress(ourZip, opt, { src + "/" + kDoc, src + "/" + kTwo }), "compress ours.zip");
	CHECK(eng.open(ourZip), "open ours.zip");
	names.clear();
	for (const NZEntry& e : eng.entries()) names.insert(e.path);
	CHECK(names.count(kDoc) == 1 && names.count(kTwo) == 1, "flagged UTF-8 names still correct");

	// ── 3. tar (no name flag concept at all) via tgz ─────────────────────────
	std::string tgz = tmp + "/ours.tgz";
	NextZipEngine::CompressOptions topt; topt.format = "tgz";
	CHECK(mk.compress(tgz, topt, { src + "/" + kDoc }), "compress ours.tgz");
	// A plain bsdtar tar too (pax headers, UTF-8 names).
	std::string tar = tmp + "/bsd.tar";
	cmd = "cd '" + src + "' && tar cf '" + tar + "' '" + kDoc + "'";
	CHECK(system(cmd.c_str()) == 0, "bsdtar created bsd.tar");
	CHECK(eng.open(tar), "open bsd.tar");
	names.clear();
	for (const NZEntry& e : eng.entries()) names.insert(e.path);
	CHECK(names.count(kDoc) == 1, "tar entry name correct");

	printf("%s (%d failures) — tmp %s\n", g_fail ? "FAILED" : "ALL OK", g_fail, tmp.c_str());
	if (!g_fail) { std::string rm = "rm -rf '" + tmp + "'"; system(rm.c_str()); }
	return g_fail ? 1 : 0;
}
