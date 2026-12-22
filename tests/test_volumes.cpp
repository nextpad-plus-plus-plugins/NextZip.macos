/* test_volumes.cpp — split (multi-volume) and header-encrypted archives (GH #4).
 *
 * Needs the rarfile project's fixtures (ISC licence, github.com/markokr/rarfile
 * test/files): rar5-vols.part1-3.rar, rar3-vols.part1-3.rar, rar5-psw.rar,
 * rar5-hpsw.rar, rar3-comment-hpsw.rar. Point NZ_FIXTURES at the folder.
 *
 * Build/run: NZ_FIXTURES=… tests/build_test.sh test_volumes --run
 */
#include "../src/SevenZipEngine.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <sys/stat.h>
#include <unistd.h>

static int g_fail = 0;
#define CHECK(cond, msg) do { if (cond) printf("  ok   %s\n", msg); else { printf("  FAIL %s\n", msg); g_fail++; } } while (0)

static long long fileSize(const std::string& p) { struct stat st; return ::stat(p.c_str(), &st) == 0 ? (long long)st.st_size : -1; }
static bool hasEntry(const NextZipEngine& e, const char* path) {
	for (const NZEntry& x : e.entries()) if (x.path == path) return true;
	return false;
}
static bool copyFile(const std::string& from, const std::string& to) {
	std::string cmd = "cp '" + from + "' '" + to + "'";
	return system(cmd.c_str()) == 0;
}
static bool writeFile(const std::string& p, const char* text) {
	FILE* f = fopen(p.c_str(), "wb"); if (!f) return false;
	fputs(text, f); fclose(f); return true;
}

int main() {
	const char* engine = getenv("NZ_ENGINE");
	const char* fx     = getenv("NZ_FIXTURES");
	const char* pwEnv  = getenv("NZ_RAR_PW");
	if (!engine || !fx) { printf("set NZ_ENGINE=/path/to/7z.so and NZ_FIXTURES=/dir/with/rar/fixtures\n"); return 2; }
	const std::string F = fx;
	const std::string PW = pwEnv ? pwEnv : "password";

	char tmpl[] = "/tmp/nz_vols_XXXXXX";
	std::string tmp = mkdtemp(tmpl);

	// ── 1. RAR5 three-volume set: all volumes followed, spanning file intact ──
	printf("== rar5 volumes\n");
	{
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(eng.open(F + "/rar5-vols.part1.rar"), "open rar5-vols.part1.rar");
		CHECK(eng.format() == "rar5", "format rar5");
		CHECK(eng.volumeCount() == 3, "volumeCount == 3");
		CHECK(eng.missingVolume().empty(), "no missing volume");
		CHECK(hasEntry(eng, "vols/bigfile.txt") && hasEntry(eng, "vols/smallfile.txt"), "both entries listed (smallfile lives in part3)");
		std::string out = tmp + "/r5";
		CHECK(eng.extract({}, out), "extract all");
		CHECK(fileSize(out + "/vols/bigfile.txt") == 205000, "bigfile.txt spans volumes: 205000 bytes");
		CHECK(fileSize(out + "/vols/smallfile.txt") == 2050, "smallfile.txt from part3: 2050 bytes");
	}

	// ── 2. Same set with part3 missing: clear error, NOT "wrong password" ──
	printf("== rar5 missing volume\n");
	{
		std::string d = tmp + "/incomplete"; mkdir(d.c_str(), 0755);
		copyFile(F + "/rar5-vols.part1.rar", d + "/rar5-vols.part1.rar");
		copyFile(F + "/rar5-vols.part2.rar", d + "/rar5-vols.part2.rar");
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(eng.open(d + "/rar5-vols.part1.rar"), "open with part3 absent still opens");
		CHECK(eng.volumeCount() == 2, "volumeCount == 2");
		CHECK(eng.missingVolume() == "rar5-vols.part3.rar", ("missingVolume == rar5-vols.part3.rar (got '" + eng.missingVolume() + "')").c_str());
		std::string out = tmp + "/r5inc";
		bool ok = eng.extract({}, out);
		CHECK(!ok, "extract fails");
		CHECK(!eng.lastErrorNeedsPassword(), "…and is NOT classified as a password problem");
		CHECK(eng.error().find("missing volume") != std::string::npos, ("error names the missing volume: " + eng.error()).c_str());
	}

	// ── 3. RAR3 (old-style) three-volume set ─────────────────────────────────
	printf("== rar3 volumes\n");
	{
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(eng.open(F + "/rar3-vols.part1.rar"), "open rar3-vols.part1.rar");
		CHECK(eng.format() == "rar", "format rar");
		CHECK(eng.volumeCount() == 3, "volumeCount == 3");
		std::string out = tmp + "/r3";
		CHECK(eng.extract({}, out), "extract all");
		CHECK(fileSize(out + "/vols/bigfile.txt") == 205000, "bigfile.txt spans volumes: 205000 bytes");
	}

	// ── 4. File-encrypted RAR5 (headers readable): extract prompts/accepts ───
	printf("== rar5 file password\n");
	{
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(eng.open(F + "/rar5-psw.rar"), "open rar5-psw.rar without a password");
		CHECK(!eng.lastErrorNeedsPassword(), "open needed no password");
		std::string out = tmp + "/r5psw";
		CHECK(!eng.extract({}, out) && eng.lastErrorNeedsPassword() && eng.error() == "password required", "extract without password → 'password required'");
		CHECK(!eng.extract({}, out, "definitely-wrong") && eng.lastErrorNeedsPassword() && eng.error() == "wrong password", "extract with wrong password → 'wrong password'");
		CHECK(eng.extract({}, out, PW), ("extract with the right password (" + PW + ")").c_str());
		CHECK(fileSize(out + "/stest1.txt") == 2048, "stest1.txt extracted (2048 bytes)");
	}

	// ── 5. Header-encrypted RAR5: open() itself needs the password ───────────
	printf("== rar5 header password\n");
	{
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(!eng.open(F + "/rar5-hpsw.rar"), "open without password fails");
		CHECK(eng.lastErrorNeedsPassword() && eng.error() == "password required", "…as 'password required'");
		CHECK(!eng.open(F + "/rar5-hpsw.rar", "definitely-wrong"), "open with wrong password fails");
		CHECK(eng.lastErrorNeedsPassword() && eng.error() == "wrong password", "…as 'wrong password'");
		CHECK(eng.open(F + "/rar5-hpsw.rar", PW), "open with the right password");
		CHECK(hasEntry(eng, "stest1.txt"), "entries listed");
		std::string out = tmp + "/r5hpsw";
		CHECK(eng.extract({}, out, PW), "extract with password");
		CHECK(fileSize(out + "/stest1.txt") == 2048, "stest1.txt extracted (2048 bytes)");
	}

	// ── 6. Header-encrypted RAR3 ─────────────────────────────────────────────
	printf("== rar3 header password\n");
	{
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(!eng.open(F + "/rar3-comment-hpsw.rar") && eng.lastErrorNeedsPassword(), "open without password → needs password");
		CHECK(eng.open(F + "/rar3-comment-hpsw.rar", PW), "open with the right password");
		CHECK(eng.entries().size() >= 1, "entries listed");
	}

	// ── 7. Header-encrypted 7z made by the engine (-mhe) ─────────────────────
	printf("== 7z header password\n");
	{
		std::string src = tmp + "/src"; mkdir(src.c_str(), 0755);
		writeFile(src + "/secret.txt", "top secret");
		NextZipEngine mk; mk.setEnginePath(engine);
		NextZipEngine::CompressOptions opt; opt.format = "7z"; opt.password = "s3cret"; opt.encryptNames = true;
		std::string arc = tmp + "/he.7z";
		CHECK(mk.compress(arc, opt, { src + "/secret.txt" }), "create header-encrypted 7z");
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(!eng.open(arc) && eng.lastErrorNeedsPassword() && eng.error() == "password required", "open without password → 'password required'");
		CHECK(!eng.open(arc, "nope") && eng.lastErrorNeedsPassword() && eng.error() == "wrong password", "open with wrong password → 'wrong password'");
		CHECK(eng.open(arc, "s3cret") && hasEntry(eng, "secret.txt"), "open with right password lists secret.txt");
		std::string out = tmp + "/he";
		CHECK(eng.extract({}, out, "s3cret") && fileSize(out + "/secret.txt") == 10, "extract with password");
	}

	// ── 8. Regression: a plain single-file archive is 1 volume, no prompt ────
	printf("== plain archive\n");
	{
		std::string src = tmp + "/src";
		NextZipEngine mk; mk.setEnginePath(engine);
		NextZipEngine::CompressOptions opt; opt.format = "zip";
		std::string z = tmp + "/plain.zip";
		CHECK(mk.compress(z, opt, { src + "/secret.txt" }), "create plain zip");
		NextZipEngine eng; eng.setEnginePath(engine);
		CHECK(eng.open(z) && eng.volumeCount() == 1 && eng.missingVolume().empty() && !eng.lastErrorNeedsPassword(), "opens: 1 volume, nothing missing, no password");
		CHECK(!eng.open(tmp + "/does-not-exist.zip") && !eng.lastErrorNeedsPassword(), "missing file: plain error, no password flag");
	}

	printf("%s (%d failures) — tmp %s\n", g_fail ? "FAILED" : "ALL OK", g_fail, tmp.c_str());
	if (!g_fail) { std::string rm = "rm -rf '" + tmp + "'"; system(rm.c_str()); }
	return g_fail ? 1 : 0;
}
