# Letters data: open sources and licences

Checked 2026-11-30. "Verified" means the licence wording was read in the source repo or official page, in some cases through an automated page summary. "Unverified" means it was not. The lookup budget was about 15; it was exceeded, because short raw-file checks were added. This is not legal advice.

## Key findings

1. **No stroke set found for Hangul, Arabic, Devanagari, Thai, Cyrillic or Latin.** One search was run, so this is not proof of absence. Draw our own paths.
2. **Kana has a permissive option.** strokesvg: kana SVGs derive from Klee One (OFL), other files MIT.
3. **There is no copyleft-free option for Chinese strokes among the sources checked.** Make Me a Hanzi, hanzi-writer-data and AnimCJK character graphics are under the Arphic Public License (APL), a copyleft font licence. Commercial use is possible; modified data must stay under APL.
4. **KanjiVG is CC BY-SA 3.0**: commercial use is allowed under that licence, with attribution and share-alike on adapted data.
5. **Readings can be permissive.** Unihan and CLDR use the Unicode licence, pinyin-pro and kuroshiro are MIT, PyThaiNLP code is Apache-2.0.
6. **Avoid in shipped code:** Aksharamukha (AGPL-3.0), Mishkal (GPL-3.0), korean-romanizer (GPL-3.0-or-later).
7. **CATT moved from CC BY-NC to Apache-2.0**; older write-ups calling it non-commercial are stale. Use the current version and check the licence of the exact model release.
8. Automatic output is not a source of truth for pinyin polyphones, kanji readings, Thai or Arabic vowels. A speaker should review it.

## Stroke data

| Source | Licence (status) | Obligations | Coverage / size |
|---|---|---|---|
| [KanjiVG](https://github.com/KanjiVG/kanjivg) | CC BY-SA 3.0 (verified) | Credit Ulrich Apel/KanjiVG, link licence, state changes, share adapted data alike; no DRM-style limits on recipients | Kanji SVGs; kana coverage, count and size unverified |
| [Make Me a Hanzi graphics.txt](https://raw.githubusercontent.com/skishore/makemeahanzi/master/COPYING) | APL (verified) | See below | 9,000+ simplified and traditional characters |
| Make Me a Hanzi dictionary.txt | LGPL-3.0-or-later (verified, same file) | Copyleft data; skip it and use Unihan | Same set |
| [hanzi-writer-data](https://raw.githubusercontent.com/chanind/hanzi-writer-data/master/README.md) | APL, separate from the Hanzi Writer code (verified) | See below | Derived from Make Me a Hanzi; count and size not stated on the page |
| Hanzi Writer code | MIT (from memory, unverified) | Keep notice | n/a |
| [AnimCJK](https://github.com/parsimonhi/animCJK/blob/master/licenses/COPYING.txt) | Graphics and character SVGs APL; other files LGPL-3.0-or-later; kana, Bopomofo and stroke SVGs optionally LGPL (verified) | APL or LGPL | Japanese 7,368; kana 187; Hanja 576; Hans 8,556; Hant 2,185 |
| [strokesvg](https://github.com/zhengkyl/strokesvg/blob/main/LICENSE) | Kana SVGs: the notice says they derive from Klee One, OFL; other files MIT (verified) | Keep OFL and MIT text; do not sell the font data by itself; treat modified SVGs as OFL | Hiragana and katakana; exact count unverified |

**APL in practice** ([text](https://raw.githubusercontent.com/skishore/makemeahanzi/master/APL/english/ARPHICPL.TXT)). Verbatim copying is allowed with ARPHICPL.TXT kept intact. Changed files need a prominent notice saying how and when. Derivatives must be freely available as a whole under APL, with no added restrictions; "freely" means liberty, not price. A subset or JSON conversion should be treated as a modification. The text excludes mere aggregation and independent parts, which supports keeping our code separate, but it does not mention apps or embedding. Counsel should confirm. Risk: medium.

**Share-alike reach.** Our reading is that CC BY-SA binds the adapted data, not independent app code. Keep it in a separate, readable file, with no encryption, and offer it for download. Android store DRM or app signing combined with CC's no-technical-restriction rule is an unresolved point; a public copy helps but does not settle it.

## Readings

- **Unihan / Unicode data**: permissive [Unicode licence](https://www.unicode.org/license.txt). Use, modify and sell; the copyright and permission notice must accompany copies or their documentation; no use of the holder's name to promote (verified). Gives per-character Mandarin readings, not context.
- **[pinyin-pro](https://github.com/zh-lx/pinyin-pro)**: MIT (verified); keep notice. Dictionary data origin inside the package unverified. Build-time use preferred.
- **[CC-CEDICT](https://cc-cedict.org/wiki/)**: CC BY-SA 4.0 (verified). Commercial use is allowed by that licence. Attribution and share-alike. Entry count not stated on the page fetched. Not needed if a curated pinyin field is kept.
- **[KANJIDIC2 / JMdict, EDRDG](https://www.edrdg.org/edrdg/licence.html)**: CC BY-SA 4.0 (verified), explicitly no commercial restriction. Attribution in documentation and website; **apps need an About-type screen, a launch screen is not enough**; a procedure for regular updates is required (web dictionary servers at least monthly). A frozen dataset inside an APK conflicts with the update rule. Risk: medium.
- **[kuroshiro](https://github.com/hexenq/kuroshiro)** MIT; **[Atilika kuromoji](https://github.com/atilika/kuromoji)** Apache-2.0 (both verified). kuromoji.js code Apache-2.0 is unverified; its [NOTICE](https://github.com/takuyaa/kuromoji.js/blob/master/NOTICE.md) says it includes mecab-ipadic data under NAIST/ICOT notices that must be reproduced when redistributed. Run at build time, hand-correct, and ship only furigana strings; do not ship the dictionary.

## Romanization

- **[CLDR](https://github.com/unicode-org/cldr)**: Unicode-licensed (LICENSE confirms Unicode notice; terms as above). Files seen under `common/transforms`: Hangul-Latin, Korean-Latin-BGN, Hiragana-Latin, Han-Latin, Arabic-Latin, Arabic-Latin-BGN, Devanagari-Latin, Cyrillic-Latin, Russian-Latin-BGN. Only `Latin-Thai` was seen in the filtered, truncated listing; Thai-Latin is unverified. These are good for tables, weak for pronunciation. **Hangul-Latin is not verified as Revised Romanization with sound changes; Arabic-Latin cannot restore unwritten vowels.**
- **[sanscript.js](https://github.com/indic-transliteration/sanscript.js)**: MIT (verified). Devanagari with IAST, ISO and ITRANS; `syncope` option for Hindi-style schwa handling, default off. Accuracy not stated.
- **[Aksharamukha](https://github.com/virtualvinodh/aksharamukha)**: README says AGPL-3.0 (verified). Do not ship or host. High risk.
- **[korean-romanizer](https://github.com/osori/korean-romanizer)**: GPL-3.0-or-later (verified). Do not bundle. Write a small Hangul decomposer instead: syllable arithmetic plus Revised Romanization rules.
- **[PyThaiNLP](https://github.com/PyThaiNLP/pythainlp)**: code Apache-2.0 (verified). Corpora and models have their own licences: unverified, check each. Standard RTGS omits tone and vowel length (general knowledge, unverified here), so teach tones separately.
- **Buckwalter / ALA-LC**: Buckwalter is a one-to-one letter code, better for engineers than learners. ALA-LC tables were not checked. Author our own short Arabic letter table.

## Arabic diacritization

| Tool | Licence | Accuracy claim |
|---|---|---|
| [CATT](https://github.com/abjadai/catt) | Apache-2.0, changed from CC BY-NC (README, verified); separate model and dataset terms not stated | [Paper](https://arxiv.org/abs/2407.03236): best model reduces diacritic error by a **relative** 30.83% (WikiNews) and 35.21% (CATT set) against evaluated systems; 9.36% relative against GPT-4-turbo. Not absolute accuracy |
| [Mishkal](https://github.com/linuxscout/mishkal) | GPL-3.0 (verified) | None checked |
| [Shakkala](https://github.com/Barqawiz/Shakkala) | README contains MIT text; GitHub classifies as "other" (partly verified) | README: up to 95%, mainly historical Arabic training data; metric not defined |
| [CAMeL Tools](https://github.com/CAMeL-Lab/camel_tools) | Code MIT (verified); **downloaded databases and models unverified, some may be restricted** | Not checked |

None is safe to publish unreviewed: case endings, names and dialect remain risks. Use CATT as a draft, then have a qualified Arabic reader approve every line. Beginners' diacritics can be authored by hand.

## Fonts

[Noto](https://github.com/notofonts/noto-fonts/blob/main/LICENSE): SIL OFL 1.1 (verified in that repo). Bundling and commercial use are allowed; keep copyright and licence text, do not sell the font alone, keep modified fonts under OFL, respect any Reserved Font Names. Noto CJK is a separate repo and its licence file was not checked (expected OFL). Subset to used glyphs; sizes not checked. Reading glyph outlines is not stroke order.

## Fifteen courses

"Own" means factual letter lists and our own paths, names and example words. Letter facts come from Unicode/CLDR or native review.

| Course | Letters data | Stroke data | Romanization / reading | Licence risk |
|---|---|---|---|---|
| ar Arabic | Unicode + own joining forms | Own, none found | Own table; reviewed vowels (CATT draft) | Low; medium until model terms checked |
| zh Chinese | Unihan + own lesson list | hanzi-writer-data subset | Curated pinyin; pinyin-pro at build | Medium (APL) |
| en English | Own / CLDR | Own | None; own sound notes | Low |
| fr French | Own / CLDR | Own + accents | Own sound notes | Low |
| de German | Own / CLDR | Own (ä ö ü ß) | Own sound notes | Low |
| hi Hindi | Unicode + own conjuncts | Own, none found | sanscript.js at build, reviewed | Low |
| it Italian | Own / CLDR | Own | Own sound notes | Low |
| ja Japanese | Unicode + own kana/kanji list | Kana: strokesvg; kanji: KanjiVG or omit | Kuroshiro at build, reviewed | Low kana; medium kanji |
| ko Korean | Unicode jamo arithmetic | Own, none found | Own Revised Romanization code | Low |
| ms Malay | Own / CLDR | Own | Own sound notes | Low |
| pt Portuguese | Own / CLDR | Own | Own sound notes | Low |
| ru Russian | Unicode / CLDR | Own print, none found | CLDR Russian-Latin or own; stress by review | Low |
| es Spanish | Own / CLDR | Own (ñ, accents) | Own sound notes | Low |
| tl Tagalog | Own / CLDR | Own (ñ, ng) | Own sound notes; stress by review | Low |
| th Thai | Unicode + own consonant classes | Own, none found | PyThaiNLP draft, reviewed + tones | Low code; medium corpora |

## Safest build approach

1. **Ship data, not tools.** Run kuroshiro, pinyin-pro, sanscript.js and PyThaiNLP in a separate build step; write reviewed strings into content JSON with source and reviewer fields. Output of ordinary tools is usually not itself covered by their code licence, but output that copies licensed dictionaries can be.
2. **Draw our own strokes** for Latin, Cyrillic, Hangul, Arabic, Devanagari and Thai. Record ordered points, direction and tolerance against public school models used only as reference; do not trace copyrighted charts or licensed data. Have a teacher check order. Hangul needs only 24 basic jamo at first.
3. **Use strokesvg for kana**, with OFL and MIT notices.
4. **Strict no-copyleft version:** omit Chinese and kanji animation, and show a Noto glyph with stroke count and pinyin/furigana. "Trace over glyph" practice makes no stroke-order claim. Unihan supplies stroke counts subject to review. OFL is itself copyleft for fonts, but does not reach app code.
5. **If Hanzi/kanji strokes are required:** keep hanzi-writer-data or KanjiVG as separate unmodified files under `data/third_party/<name>/`, with licence, source version and change notice; load at runtime. Do not merge into JS bundles, encrypt or mix APL and BY-SA files. Publish the same data openly.
6. **Never** import AGPL/GPL packages into the app, server function or bundle. Pin versions and fail the build on an unlisted licence.
7. Add a Licences screen in web and Android (Unicode, MIT, Apache, OFL, then APL/CC BY-SA if used). Use `legal/credits.html`.
8. Before release, resolve the unverified items: KanjiVG kana and store distribution, Hanzi Writer code, kuromoji.js code, PyThaiNLP corpora, CAMeL data, CATT model terms, Noto CJK, pinyin-pro dictionary.
