# NextZip tools

## Localization

NextZip's UI strings are ID-keyed, the way Notepad++ localizes on Windows:

- `src/NextZipStrings.h` — the `NZStr` enum; every user-visible string has a
  permanent numeric ID (never renumber or reuse one).
- `resources/localization/english.xml` — the registry: `<Item id="…" name="…"/>`
  for every ID, grouped per UI area. English text lives here, not in code.
- `resources/localization/<stem>.xml` — one file per language (`chinese.xml`,
  `german.xml`, …), same structure; an ID a file lacks falls back to English.
- `src/NextZipLocalizer.{h,mm}` — loads english.xml + the active language at
  startup; `NZ(id)` / `NZF(id, …)` in code. The plugin follows the host's
  language (Nextpad++'s `language` default, `chineseSimplified` → `chinese`);
  the app follows the system languages.

### Adding or changing strings

1. Add the ID to `NZStr` and the English row to `english.xml` (same commit).
2. Use `NZ(NZS_…)` in code.
3. Draft translations: `tools/translate_l10n.py` (below), then review.
4. `tests/build_test.sh test_l10n --run` — every enum ID has an English row,
   every language file uses only registered IDs, printf placeholders match.

### `translate_l10n.py`

Delta-only machine drafting with googletrans (ported from the Nextpad++ host
pipeline): existing rows in a language file are never re-translated; only
missing IDs are sent to Google, with `%@`/`%lu`/… placeholders and product
names protected by sentinels and any reordering rejected.

```sh
tools/translate_l10n.py                     # 14 major languages → tools/l10n-pending/
tools/translate_l10n.py --langs german      # one language
tools/translate_l10n.py --apply             # also write resources/localization/<stem>.xml
```

Review `tools/l10n-pending/<stem>.tsv` (`source` column: `google`,
`google(identical)` = Google returned English, `fallback(placeholder)` = rejected
reorder with Google's text in `rejected`, `kept` = pre-existing row). Edit the
XML by hand for anything wrong; reruns keep hand edits.

Language stems match the host's `resources/localization/*.xml` names except
`chinese` (= host `chineseSimplified`).
