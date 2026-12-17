#!/usr/bin/env bash
# Build (and optionally flash) the TTGO VGA32 frontend.
#
#   esp32/TTGO-VGA32-A800/build.sh            compile only
#   esp32/TTGO-VGA32-A800/build.sh /dev/ttyACM0   compile and upload
#   esp32/TTGO-VGA32-A800/build.sh --bootloader   compile for the ESP-WORKS SD
#     bootloader; the files for the card are left in build/sd/ATARI800/
#
# Requires arduino-cli with esp32:esp32@2.0.17 (FabGL 1.0.9 does not build on
# core 3.x) and the FabGL library. The shared core is copied into src/core
# because the Arduino builder only compiles sources inside the sketch folder.
set -euo pipefail

SKETCH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SKETCH_DIR/../.." && pwd)"
FQBN="esp32:esp32:esp32wrover:PartitionScheme=huge_app"
# Must be identical for C and C++ so both see the same Atari layout.
CORE_FLAGS="-include esp_attr.h -DA800_HOT=IRAM_ATTR -DA800_NO_PSRAM_MEMW=1 -DA800_LINE_BUFFER=1 -DA800_AUDIO_BUFFER=1024 -DNO_SAVE_STATE=1 -DA800_UNDOCUMENTED_OPCODES=1"
BUILD_DIR="$SKETCH_DIR/build"
BOOTLOADER=0
if [ "${1:-}" = "--bootloader" ]; then
  if [ $# -ne 1 ]; then
    echo "--bootloader takes no port: copy the output to the SD card" >&2
    exit 2
  fi
  BOOTLOADER=1
  BUILD_DIR="$SKETCH_DIR/build/bootloader"
  CORE_FLAGS="$CORE_FLAGS -DA800_BOOTLOADER=1"
  shift
fi

mkdir -p "$SKETCH_DIR/src/core"
rm -f "$SKETCH_DIR/src/core/"*.[ch]
for f in 6502 Atari Antic AtariIo Gtia Pia Pokey; do
  cp "$ROOT/$f.c" "$ROOT/$f.h" "$SKETCH_DIR/src/core/"
done
cp "$ROOT/Palette.h" "$SKETCH_DIR/src/core/"

arduino-cli compile --fqbn "$FQBN" \
  --build-path "$BUILD_DIR" \
  --build-property "compiler.optimization_flags=-O2" \
  --build-property "compiler.c.extra_flags=$CORE_FLAGS" \
  --build-property "compiler.cpp.extra_flags=$CORE_FLAGS" \
  --output-dir "$BUILD_DIR/out" \
  "$SKETCH_DIR"

if [ "$BOOTLOADER" = 1 ]; then
  BIN="$BUILD_DIR/out/TTGO-VGA32-A800.ino.bin"
  MAX=$((0x2C0000)) # size of the bootloader's ota_0 partition
  SIZE=$(wc -c < "$BIN")
  if [ "$SIZE" -gt "$MAX" ]; then
    echo "firmware is $SIZE bytes; the bootloader's limit is $MAX" >&2
    exit 1
  fi
  VERSION=$(sed -n 's/^#define FIRMWARE_VERSION "\(.*\)"/\1/p' "$SKETCH_DIR/config.h")
  SD_DIR="$SKETCH_DIR/build/sd/ATARI800"
  mkdir -p "$SD_DIR"
  cp "$BIN" "$SD_DIR/firmware.bin"
  printf 'Atari800_%s\n' "$VERSION" > "$SD_DIR/version.txt"
  echo "Copy $SD_DIR to the root of the SD card ($SIZE of $MAX bytes)"
fi

if [ $# -ge 1 ]; then
  arduino-cli upload --fqbn "$FQBN" -p "$1" --input-dir "$SKETCH_DIR/build/out" "$SKETCH_DIR"
fi
