#!/usr/bin/env python3
"""
translate_l10n.py — machine-draft NextZip language files from the ID registry.

NextZip localizes Notepad++-style: resources/localization/english.xml is the
registry (<Item id="…" name="…"/> for every ID in src/NextZipStrings.h) and
each resources/localization/<stem>.xml mirrors the IDs it translates; a missing
ID falls back to English at runtime (src/NextZipLocalizer.mm).

This tool fills in what a language file LACKS — it is delta-only: rows that
already exist in <stem>.xml are kept verbatim (human-reviewed text is never
re-translated), only missing IDs are sent to Google (googletrans, the same
client the Nextpad++ host pipeline uses, with its placeholder protection,
batching, per-call timeout and circuit breaker).

Placeholders (%@ %lu %llu %s %zu %d …) and line breaks are swapped for {n}
sentinels before translating and restored after; a result whose sentinel set or
ORDER changed is REJECTED (English kept, Google's text saved in the TSV for
hand-fixing) — a reordered %-argument would be a runtime bug.

Outputs
  tools/l10n-pending/<stem>.tsv   review table: id, source, english, translation[, rejected]
  tools/l10n-pending/<stem>.xml   the complete proposed language file
  --apply                         also write it to resources/localization/<stem>.xml

Usage
  tools/translate_l10n.py                      # default 14 languages → tools/l10n-pending/
  tools/translate_l10n.py --langs german,french
  tools/translate_l10n.py --apply              # write the proposed files into resources/localization/
  tools/translate_l10n.py --no-net             # English-fallback files only (structure check)
  tools/translate_l10n.py --limit 5            # quick network smoke test
  tools/translate_l10n.py --ids 1643,1724 --langs japanese --apply   # retry specific rows
Run with plain python3 (not -I): googletrans lives in the user site-packages.
Afterwards run `tests/build_test.sh test_l10n --run` (IDs, placeholders, completeness).
"""
import os, re, sys, time, argparse
import xml.etree.ElementTree as ET

TOOLS = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(TOOLS)
LOC = os.path.join(REPO, "resources", "localization")
OUT = os.path.join(TOOLS, "l10n-pending")

DELAY = 1.0
BATCH_CHARS = 3500
BATCH = 25

# stem -> (Google code, native display name for Native-Langue/@name)
LANGS = {
    "chinese":              ("zh-cn", "中文简体"),
    "taiwaneseMandarin":    ("zh-tw", "繁體中文"),
    "german":               ("de",    "Deutsch"),
    "french":               ("fr",    "Français"),
    "spanish":              ("es",    "Español"),
    "italian":              ("it",    "Italiano"),
    "portuguese":           ("pt",    "Português"),
    "brazilian_portuguese": ("pt",    "Português (Brasil)"),
    "russian":              ("ru",    "Русский"),
    "japanese":             ("ja",    "日本語"),
    "korean":               ("ko",    "한국어"),
    "dutch":                ("nl",    "Nederlands"),
    "polish":               ("pl",    "Polski"),
    "turkish":              ("tr",    "Türkçe"),
    "ukrainian":            ("uk",    "Українська"),
    "czech":                ("cs",    "Čeština"),
    "swedish":              ("sv",    "Svenska"),
    "arabic":               ("ar",    "العربية"),
    "hungarian":            ("hu",    "Magyar"),
    "greek":                ("el",    "Ελληνικά"),
    "vietnamese":           ("vi",    "Tiếng Việt"),
    "indonesian":           ("id",    "Bahasa Indonesia"),
}
DEFAULT_LANGS = ["german", "french", "spanish", "italian", "portuguese", "brazilian_portuguese",
                 "russian", "japanese", "korean", "dutch", "polish", "turkish", "ukrainian",
                 "taiwaneseMandarin"]

# Tokens that must survive translation untouched (product names, format names).
_SPEC = re.compile(r"%[0-9.\-]*(?:l{1,2}|z|h)?[@dusxXfp]|\n|NextZip|Nextpad\+\+|7-Zip|RAR5|RAR|unRAR|GPL|LGPL|CRC32|CRC|SHA|SFX|7z|macOS|GitHub|CPU|tc=off|100m")
_SENT = re.compile(r"[{｛]\s*(\d+)\s*[}｝]")
_ITEM = re.compile(r'^([ \t]*)<Item id="(\d+)" name="([^"]*)"\s*/>[ \t]*$')

def unescape_attr(s):
    return (s.replace("&#10;", "\n").replace("&quot;", '"').replace("&lt;", "<")
             .replace("&gt;", ">").replace("&amp;", "&"))

def escape_attr(s):
    return (s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
             .replace('"', "&quot;").replace("\n", "&#10;"))

def protect(s):
    toks = []
    def rep(m):
        toks.append(m.group(0))
        return "{%d}" % (len(toks) - 1)
    return _SPEC.sub(rep, s), toks

def restore(t, toks):
    """Every sentinel must come back exactly once, and the %-format ones in their
    original order (a swapped %-argument is a runtime bug). Literal tokens
    (product/format names) may legitimately move — "GitHub の NextZip"."""
    found = [int(x) for x in _SENT.findall(t)]
    if sorted(found) != list(range(len(toks))):
        return t, False
    fmt_order = [i for i in found if toks[i].startswith("%")]
    if fmt_order != sorted(fmt_order):
        return t, False
    return _SENT.sub(lambda m: toks[int(m.group(1))], t), True

def read_items(path):
    """Ordered list of (id, text) from <Item id name/> rows; other lines kept for templating."""
    items, lines = [], []
    with open(path, encoding="utf-8") as f:
        for ln in f.read().split("\n"):
            m = _ITEM.match(ln)
            lines.append(ln)
            if m:
                items.append((m.group(2), unescape_attr(m.group(3))))
    return items, lines

# ---------------- Google (ported from the host's prepare_l10n_pending.py) ----------------
_tr = None
_fails = 0
_circuit_open = False
CIRCUIT_LIMIT = 6
CALL_TIMEOUT = 25

class _CallTimeout(Exception):
    pass

def _alarm(signum, frame):
    raise _CallTimeout()

def _google(text, code):
    global _tr, _fails, _circuit_open
    if _circuit_open:
        raise RuntimeError("circuit open")
    import signal
    if _tr is None:
        from googletrans import Translator
        _tr = Translator()
        signal.signal(signal.SIGALRM, _alarm)
    last = None
    for attempt in range(2):
        try:
            time.sleep(DELAY)
            signal.alarm(CALL_TIMEOUT)
            try:
                out = _tr.translate(text, src="en", dest=code).text
            finally:
                signal.alarm(0)
            _fails = 0
            return out
        except ValueError:
            raise
        except Exception as e:
            last = e
            _fails += 1
            if _fails >= CIRCUIT_LIMIT:
                _circuit_open = True
                print(f"\n!! {CIRCUIT_LIMIT} consecutive Google failures ({type(e).__name__}: {e}) — "
                      f"circuit open, remaining strings fall back to English; rerun later", flush=True)
                raise
            time.sleep(2.0 + 2 * attempt)
    raise last

def translate_batch(texts, code):
    if not texts:
        return []
    if len(texts) > 1:
        joined = "\n".join(texts)
        if len(joined) <= BATCH_CHARS:
            try:
                out = _google(joined, code).split("\n")
                if len(out) == len(texts):
                    return [o.strip() for o in out]
            except Exception:
                pass
        if len(texts) > 2:
            mid = len(texts) // 2
            return translate_batch(texts[:mid], code) + translate_batch(texts[mid:], code)
    res = []
    for t in texts:
        try:
            res.append(_google(t, code).strip())
        except Exception:
            res.append(None)
    return res

def tsv_cell(s):
    return (s or "").replace("\\", "\\\\").replace("\t", "\\t").replace("\n", "\\n")

# ---------------- per language ----------------
def build_language(stem, english, template_lines, args):
    code, native = LANGS[stem]
    existing = {}
    path = os.path.join(LOC, stem + ".xml")
    if os.path.exists(path):
        for i, t in read_items(path)[0]:
            existing[i] = t
    retry = set(args.ids.split(",")) if args.ids else set()
    missing = [(i, t) for i, t in english if i not in existing or i in retry]
    rows = {}   # id -> (source, translation, rejected)
    for i, t in english:
        if i in existing and i not in retry:
            rows[i] = ("kept", existing[i], "")
    if args.limit:
        for i, t in missing[args.limit:]:
            rows[i] = ("pending(limit)", t, "")
        missing = missing[:args.limit]
    # Strings that are not language at all (product name) are copied as-is.
    pending = []
    for i, t in missing:
        if t.strip() in ("NextZip", "CRC", "CRC SHA", "OK", "%@"):
            rows[i] = ("copied", t, "")
        else:
            pending.append((i, t))
    if args.no_net or not pending:
        for i, t in pending:
            rows[i] = ("fallback(no-net)", t, "")
    else:
        prot = [protect(t) for _, t in pending]
        for start in range(0, len(pending), BATCH):
            chunk = pending[start:start + BATCH]
            raw = translate_batch([p[0] for p in prot[start:start + BATCH]], code)
            for (i, t), (p, toks), r in zip(chunk, prot[start:start + BATCH], raw):
                if r is None:
                    rows[i] = ("fallback(err)", t, "")
                    continue
                text, ok = restore(r, toks)
                if not ok:
                    rows[i] = ("fallback(placeholder)", t, r)
                elif text.strip() == t.strip():
                    rows[i] = ("google(identical)", text, "")
                else:
                    rows[i] = ("google", text, "")
            print(f"  {stem}: {min(start + BATCH, len(pending))}/{len(pending)}", flush=True)

    # TSV for review
    os.makedirs(OUT, exist_ok=True)
    en_map = dict(english)
    with open(os.path.join(OUT, stem + ".tsv"), "w", encoding="utf-8") as f:
        f.write("id\tsource\tenglish\ttranslation\trejected\n")
        for i, _ in english:
            src, tr, rej = rows[i]
            f.write(f"{i}\t{src}\t{tsv_cell(en_map[i])}\t{tsv_cell(tr)}\t{tsv_cell(rej)}\n")

    # Full language file from english.xml's structure (comments stay English).
    out_lines = []
    for ln in template_lines:
        m = _ITEM.match(ln)
        if m:
            i = m.group(2)
            out_lines.append(f'{m.group(1)}<Item id="{i}" name="{escape_attr(rows[i][1])}"/>')
        elif 'Native-Langue name="English" filename="english.xml"' in ln:
            out_lines.append(ln.replace('name="English" filename="english.xml"',
                                        f'name="{native}" filename="{stem}.xml"'))
        else:
            out_lines.append(ln)
    text = "\n".join(out_lines)
    with open(os.path.join(OUT, stem + ".xml"), "w", encoding="utf-8") as f:
        f.write(text)
    if args.apply:
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    counts = {}
    for src, _, _ in rows.values():
        counts[src] = counts.get(src, 0) + 1
    return counts

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--langs", help="comma-separated stems (default: the 14 major languages)")
    ap.add_argument("--apply", action="store_true", help="write results into resources/localization/")
    ap.add_argument("--no-net", action="store_true", help="no Google calls; English fallback rows")
    ap.add_argument("--limit", type=int, default=0, help="translate at most N missing strings per language")
    ap.add_argument("--ids", help="comma-separated IDs to re-translate even if the file already has them")
    args = ap.parse_args()

    english, template = read_items(os.path.join(LOC, "english.xml"))
    if not english:
        sys.exit("english.xml has no <Item> rows")
    stems = [s.strip() for s in args.langs.split(",")] if args.langs else DEFAULT_LANGS
    unknown = [s for s in stems if s not in LANGS]
    if unknown:
        sys.exit(f"unknown language stem(s): {', '.join(unknown)} — add them to LANGS")
    print(f"registry: {len(english)} IDs; languages: {', '.join(stems)}")
    for stem in stems:
        counts = build_language(stem, english, template, args)
        summary = ", ".join(f"{k}={v}" for k, v in sorted(counts.items()))
        print(f"{stem}: {summary}" + ("  → applied" if args.apply else ""))
    print(f"review tables + proposed files in {OUT}")

if __name__ == "__main__":
    main()
