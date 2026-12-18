# CrossEye and upstream CrossPoint

CrossEye 2.0 is CrossPoint Reader **2.1.0** (tag `2.1.0`, 2026-12-15) with CrossEye's changes carried
over. Upstream is the remote named `crosspoint` (push disabled).

```bash
git fetch crosspoint --tags
git log --oneline 2.1.0..crosspoint/develop      # what upstream has done since
```

## Builds

Every CrossEye change ships for **both** chips. One binary cannot cover both: the X3 and X4 are
ESP32-C3, the X4 Classic is ESP32-S3 (different drivers, buttons, SD interface).

| Device | Dev env | Release env | Release asset |
|---|---|---|---|
| X3 + X4 (ESP32-C3, detected at boot) | `default` / `notoserif` | `gh_release` / `gh_release_notoserif` | `crosseye-<tag>-x3-x4[-notoserif].bin` |
| X4 Classic (ESP32-S3) | `x4c` / `x4c-notoserif` | `x4c-gh_release` / `x4c-gh_release_notoserif` | `crosseye-<tag>-x4c[-notoserif].bin` |

Bitter is the default built-in reader face; the `notoserif` variants swap in Noto Serif. A build ships
exactly one family.

The on-device updater reads `RazorGold/CrossEye` releases (upstream's points at CrossPoint's), and
looks for `crosseye-<tag>-x3-x4.bin` / the board's suffix. Tag releases `X.Y.Z` so its version parse works.

## What CrossEye adds on top of upstream

| Area | Where |
|---|---|
| Reading Stats (Words/Min), home entry, reader-menu entry | `src/activities/reader/*Stats*`, `WpmHistogram`, `WordTokenRule`, `HomeActivity`, `EpubReaderActivity` |
| Bitter / Noto Serif as the single built-in reader family | `src/readerFont.h`, `lib/EpdFont/scripts/convert-reader-fonts.sh` |
| Focus Reading skips 1-2 letter words | `ParsedText.cpp` (`FOCUS_READING_MIN_WORD_CHARS`), section cache v81 |
| Rebrand (boot, sleep, web UI, strings) | `STR_CROSSPOINT`, `src/network/html`, `Logo120.h` |
| OTA points at CrossEye releases | `src/network/OtaUpdater.cpp` |

Upstream adopted the X3 battery-latch fix itself, so CrossEye no longer carries a patch for it.

## Data carried over from CrossEye 1.x (v2-v4)

- **Stats** live inside each book's cache directory. Upstream renames the old `epub_<hash>` directory to
  `epub_<hash>_<size>_<mtime>` on first open (the whole directory, so `stats_v6.bin` moves with it);
  only `sections/` is dropped. `global_stats.bin` is untouched.
- **Settings** (`/.crosspoint/settings.json`): `trackReadingStats` and `readingIdleTimeThresholdUnits`
  keep their keys. Upstream folds the old font-size slot to a point size and the old line-spacing slot
  to the new scale. CrossEye additionally keeps a stored `fontFamily` of 0 as the built-in face; upstream
  would map it to an SD "NotoSerif" family.
- **Layout caches** are re-laid out once per chapter (section version 81).

## Fonts

`lib/EpdFont/scripts/fontconvert.py` is upstream's, plus four CrossInk-derived options: `--darken-aa`,
`--font-include-intervals`, `FT_LOAD_NO_BITMAP`, and zero-width glyphs for invisible controls. Regenerate the
reader families with `lib/EpdFont/scripts/convert-reader-fonts.sh`, then `build-font-ids.sh > src/fontIds.h`.
