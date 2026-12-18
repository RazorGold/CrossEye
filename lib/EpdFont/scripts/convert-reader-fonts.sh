#!/bin/bash

set -e

# CrossEye: regenerates the two built-in READER families (Bitter, Noto Serif). Upstream
# convert-builtin-fonts.sh still owns the UI fonts. Run share_builtin_tables.py afterwards
# exactly as upstream does for its own faces.
cd "$(dirname "$0")"

EMOJI_FONT="../builtinFonts/source/NotoEmoji/NotoEmoji-Regular.ttf"
SYMBOLS_FONT="../builtinFonts/source/NotoSymbols/NotoSansSymbols-Regular.ttf"
PHM_FONT="../builtinFonts/source/NotoSansCJKsc/NotoSansCJKsc-Regular.otf"

# Additional Unicode intervals to include beyond the default Latin/Cyrillic/math set.
# 0x2669-0x266F: Music notes and accidentals (♩♪♫♬♭♮♯)
# Emoticons subset, excluding lower-value faces to keep firmware size down.
# 0x1F44B-0x1F44F: Hand gesture emojis (👋👌👍👎👏)
# 0x2764: Heart symbol (❤️)
# 0x03BB: Greek lambda (λ)
# 0x0410-0x0414, 0x0418, 0x041B, 0x041D-0x0423, 0x0425, 0x0427,
# 0x042B-0x042C, 0x042E-0x0432, 0x0434-0x0435, 0x0437, 0x043A,
# 0x043D-0x043E, 0x0440, 0x0442, 0x0446, 0x044C, 0x044E: Cyrillic subset
# 0x2113: Script small l (ℓ)
COMMON_FALLBACK_INTERVALS=(
  --additional-intervals 0x03BB,0x03BB
  --additional-intervals 0x0410,0x0414
  --additional-intervals 0x0418,0x0418
  --additional-intervals 0x041B,0x041B
  --additional-intervals 0x041D,0x0423
  --additional-intervals 0x0425,0x0425
  --additional-intervals 0x0427,0x0427
  --additional-intervals 0x042B,0x042C
  --additional-intervals 0x042E,0x0432
  --additional-intervals 0x0434,0x0435
  --additional-intervals 0x0437,0x0437
  --additional-intervals 0x043A,0x043A
  --additional-intervals 0x043D,0x043E
  --additional-intervals 0x0440,0x0440
  --additional-intervals 0x0442,0x0442
  --additional-intervals 0x0446,0x0446
  --additional-intervals 0x044C,0x044C
  --additional-intervals 0x044E,0x044E
  --additional-intervals 0x2113,0x2113
)

EMOJI_ONLY_INTERVALS=(
  --additional-intervals 0x2669,0x266F
  --additional-intervals 0x1F600,0x1F607
  --additional-intervals 0x1F609,0x1F614
  --additional-intervals 0x1F618,0x1F618
  --additional-intervals 0x1F61A,0x1F61A
  --additional-intervals 0x1F61C,0x1F61D
  --additional-intervals 0x1F620,0x1F622
  --additional-intervals 0x1F624,0x1F625
  --additional-intervals 0x1F629,0x1F629
  --additional-intervals 0x1F62C,0x1F62E
  --additional-intervals 0x1F631,0x1F635
  --additional-intervals 0x1F641,0x1F642
  --additional-intervals 0x1F644,0x1F644
  --additional-intervals 0x1F44B,0x1F44F
  --additional-intervals 0x2764,0x2764
)

BASE_FALLBACK_INTERVALS=(
  "${COMMON_FALLBACK_INTERVALS[@]}"
  "${EMOJI_ONLY_INTERVALS[@]}"
)

PHM_INTERVALS=(
  --additional-intervals 0x4F1A,0x4F1A
  --additional-intervals 0x53BB,0x53BB
  --additional-intervals 0x5458,0x5458
  --additional-intervals 0x59DA,0x59DA
  --additional-intervals 0x5B98,0x5B98
  --additional-intervals 0x5BA4,0x5BA4
  --additional-intervals 0x5E26,0x5E26
  --additional-intervals 0x6211,0x6211
  --additional-intervals 0x62C9,0x62C9
  --additional-intervals 0x653E,0x653E
  --additional-intervals 0x6746,0x677F
  --additional-intervals 0x7532,0x7532
  --additional-intervals 0x7684,0x7684
  --additional-intervals 0x8BAE,0x8BAE
  --additional-intervals 0x8BF7,0x8BF7
  --additional-intervals 0x91CA,0x91CA
)

CHAREINK_FALLBACK_RANGES=(
  0x03BB,0x03BB
  0x0410,0x0414
  0x0418,0x0418
  0x041B,0x041B
  0x041D,0x0423
  0x0425,0x0425
  0x0427,0x0427
  0x042B,0x042C
  0x042E,0x0432
  0x0434,0x0435
  0x0437,0x0437
  0x043A,0x043A
  0x043D,0x043E
  0x0440,0x0440
  0x0442,0x0442
  0x0446,0x0446
  0x044C,0x044C
  0x044E,0x044E
  0x2113,0x2113
)

EMOJI_FALLBACK_RANGES=(
  0x1F600,0x1F607
  0x1F609,0x1F614
  0x1F618,0x1F618
  0x1F61A,0x1F61A
  0x1F61C,0x1F61D
  0x1F620,0x1F622
  0x1F624,0x1F625
  0x1F629,0x1F629
  0x1F62C,0x1F62E
  0x1F631,0x1F635
  0x1F641,0x1F642
  0x1F644,0x1F644
  0x1F44B,0x1F44F
  0x2764,0x2764
)

SYMBOL_FALLBACK_RANGES=(
  0x2669,0x266F
)

PHM_FALLBACK_RANGES=(
  0x4F1A,0x4F1A
  0x53BB,0x53BB
  0x5458,0x5458
  0x59DA,0x59DA
  0x5B98,0x5B98
  0x5BA4,0x5BA4
  0x5E26,0x5E26
  0x6211,0x6211
  0x62C9,0x62C9
  0x653E,0x653E
  0x6746,0x677F
  0x7532,0x7532
  0x7684,0x7684
  0x8BAE,0x8BAE
  0x8BF7,0x8BF7
  0x91CA,0x91CA
)

READING_FONT_SIZES=(8 9 10 12 14 16 18 20)
READING_FONT_STYLES=("Regular" "Bold" "Italic" "BoldItalic")
READING_FONT_SIZES=(12 14 16 18)
READING_FONT_STYLES=("Regular" "Bold" "Italic" "BoldItalic")
READING_FONT_RENDER_ARGS=(--2bit --compress --pnum --zopfli --darken-aa)
OUT=../builtinFonts

font_include_args() {
  local face_index="$1"; shift
  for range in "$@"; do printf '%s\n' --font-include-intervals "${face_index}:${range}"; done
}

for size in "${READING_FONT_SIZES[@]}"; do
  for style in "${READING_FONT_STYLES[@]}"; do
    lower="$(echo $style | tr '[:upper:]' '[:lower:]')"

    # Bitter: ChareInk7 supplies the Cyrillic/Greek subset, then emoji, symbols, and (Regular only) CJK.
    name="bitter_${size}_${lower}"
    stack=("../builtinFonts/source/Bitter/Bitter-${style}.ttf" "../builtinFonts/source/ChareInk7/ChareInk7-${style}.ttf")
    intervals=("${BASE_FALLBACK_INTERVALS[@]}")
    include=($(font_include_args 1 "${CHAREINK_FALLBACK_RANGES[@]}"))
    stack+=("$EMOJI_FONT");   include+=($(font_include_args $(( ${#stack[@]} - 1 )) "${EMOJI_FALLBACK_RANGES[@]}"))
    stack+=("$SYMBOLS_FONT"); include+=($(font_include_args $(( ${#stack[@]} - 1 )) "${SYMBOL_FALLBACK_RANGES[@]}"))
    if [[ "$style" == "Regular" ]]; then
      intervals+=("${PHM_INTERVALS[@]}")
      stack+=("$PHM_FONT");   include+=($(font_include_args $(( ${#stack[@]} - 1 )) "${PHM_FALLBACK_RANGES[@]}"))
    fi
    python fontconvert.py "$name" "$size" "${stack[@]}" "${intervals[@]}" "${include[@]}" "${READING_FONT_RENDER_ARGS[@]}" > "$OUT/${name}.h"
    echo "Generated $OUT/${name}.h"

    # Noto Serif: unchanged recipe (no fallbacks, no darkening) so glyph shapes match earlier builds.
    name="notoserif_${size}_${lower}"
    python fontconvert.py "$name" "$size" "../builtinFonts/source/NotoSerif/NotoSerif-${style}.ttf" --2bit --compress --pnum --zopfli > "$OUT/${name}.h"
    echo "Generated $OUT/${name}.h"
  done
done

