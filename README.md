# TTGO VGA32 Atari 800

An Atari 400/800 and XL/XE emulator for the **LILYGO TTGO VGA32 v1.4**
(ESP32-WROVER, 4 MB PSRAM). Plug in a VGA monitor, a PS/2 keyboard and a
microSD card, and it boots into an Atari. Current firmware: **0.3.0**.

It is a port of `a800`, a small and readable Atari emulator in C. For the
emulator core, the desktop SDL2 build, WASMCART packaging and the validation
tools, see the **[original a800 README](README-a800.md)**.

## Features

- Atari XL, 800 OS-B or 800 OS-A, with BASIC on or off
- ATR disk images (read-only) and XEX executables from microSD
- 8 KB and 16 KB cartridges (`.rom`, `.car` types 1 and 2)
- VGA video through FabGL, POKEY audio through the ESP32 DAC
- PS/2 keyboard with US, Latin American Spanish, Italian and Brazilian ABNT2
  layouts
- Key mapper: assign any PC key to a key of the 800XL keyboard
- PS/2 mouse as joystick 0
- On-screen supervisor menu (F12) for disks, cartridges, reset and settings
- NTSC by default; PAL is selectable but untested

## Hardware

- LILYGO TTGO VGA32 v1.4
- VGA monitor
- PS/2 keyboard, and optionally a PS/2 mouse
- microSD card (FAT)
- Speaker or headphones on the board's audio output

Pin assignments are in [`config.h`](esp32/TTGO-VGA32-A800/config.h).

## SD card

ROMs are not included. Lay out the card like this:

```text
/atari/
├── roms/
│   ├── ATARIXL.ROM     16 KB XL/XE OS
│   ├── ATARIBAS.ROM     8 KB BASIC (optional)
│   ├── ATARIOSB.ROM    10 KB 800 OS-B (optional)
│   └── ATARIOSA.ROM    10 KB 800 OS-A (optional)
├── autorun.txt         optional: name of an ATR or XEX to boot
└── ...                 your .atr, .xex, .rom and .car files, subfolders allowed
```

If the XL OS is missing, the firmware tries OS-B (and XL if a selected 800 OS
is missing). The last mounted disk is remembered; `autorun.txt` is used when
there is none.

## Build and flash

Requirements:

- [`arduino-cli`](https://arduino.github.io/arduino-cli/)
- `esp32:esp32` core **2.0.17** (FabGL does not build on core 3.x)
- **FabGL 1.0.9** library

```sh
esp32/TTGO-VGA32-A800/build.sh                 # compile only
esp32/TTGO-VGA32-A800/build.sh /dev/ttyACM0    # compile and flash
```

**Take the microSD card out while flashing.** The card holds GPIO2 high and
the ESP32 fails with `Wrong boot mode (0xa)`. Put it back afterwards and press
reset.

Logs, including the frame rate, are on the serial port at 115200 baud.

## SD bootloader

The firmware can run under the
[ESP-WORKS ESP32 Bootloader](https://github.com/ESP-WORKS/ESP32_Bootloader),
which keeps several emulators on one SD card and flashes the one you pick.

1. Install the bootloader on the board, following its README.
2. Build the image for it:

   ```sh
   esp32/TTGO-VGA32-A800/build.sh --bootloader
   ```

3. Copy `esp32/TTGO-VGA32-A800/build/sd/ATARI800/` (it holds `firmware.bin` and
   `version.txt`) to the root of the card, next to the `/atari/` folder.
4. Pick **ATARI800** in the bootloader menu.

This build erases `otadata` when it starts, so every reset goes through the
bootloader: wait for its countdown to return to the Atari, or press a key for
its menu. Use the normal build if you flash the Atari firmware on its own.

## Controls

| Input | Atari |
| --- | --- |
| Arrow keys | Joystick 0 |
| Alt (left Alt only on non-US layouts) | Fire |
| Mouse movement / either button | Joystick 0 / fire |
| F2 | OPTION |
| F3 or F11 | SELECT |
| F4 or F10 | START |
| F5 | Cold reset |
| F8 | BREAK |
| F12 | Open or close the supervisor menu |

A PC key assigned in the Key mapper types its Atari key instead of the default
above.

## Supervisor menu

Press **F12**. The emulator pauses and the menu opens; move with the arrow
keys, select with Enter, go back with Esc.

| Screen | What it does |
| --- | --- |
| **Disks** | Browse `/atari` and mount an ATR or XEX, or eject D1: |
| **Cartridge** | Insert a `.rom` or `.car`, or remove the cartridge |
| **Reset** | Warm or cold reset |
| **Setup** | OS, BASIC, NTSC/PAL, keyboard layout and the Key mapper; saved in flash |
| **About** | Firmware version, machine, media, free memory and frame rate |
| **Resume** | Return to the Atari |

## Repository layout

| Path | Contents |
| --- | --- |
| `esp32/TTGO-VGA32-A800/` | Arduino sketch: board HAL, supervisor UI, host tests |
| `*.c`, `*.h` (root) | Shared a800 emulator core, desktop frontend and tools |
| `tests/` | Core tests |
| `docs/` | Design and planning notes |

## More documentation

- [Original a800 README](README-a800.md): core, desktop build, validation
- [ROM2XEX.md](ROM2XEX.md): sparse ROM-XEX format
- [WASMCART.md](WASMCART.md): WASMCART packaging

## ⚠️ Vibe Coding Alert

Full transparency: this port was built by an ESP32 hobbyist working with AI coding assistants, not a professional embedded/C++ developer. If you're an experienced embedded engineer, you might look at this codebase and wince. That's okay.

The goal here was to scratch an itch — get an Atari 800 emulator running on cheap VGA32 hardware — and learn along the way. The code works, but it's likely missing patterns, optimizations, or elegance that only years of embedded/C++ experience can provide.

This is where you come in. If you see something that makes you cringe, please consider contributing rather than just closing the tab. This is open source specifically because human expertise is irreplaceable. Whether it's refactoring, better error handling, cycle-accuracy fixes, or architectural guidance — PRs and issues are welcome.

Think of it as a chance to mentor an AI-assisted developer through code review. We all benefit when experienced developers share their knowledge.

## Credits

- **Reinaldo Torres / CoCo Byte Club** — ESP32 port — [reyco2000@cocobyte.club](mailto:reyco2000@cocobyte.club)
- **Don Mahurin** — the original [a800](README-a800.md) emulator
- **[Atari800](https://atari800.github.io/)** — architectural and behavioral reference for a800, and source of its default palettes
- **A8E** — the flat source layout a800 follows
- **Claude Code (Anthropic)** — co-development of the ESP32 port
- **Fabrizio Di Vittorio** — [FabGL](http://www.fabgl.com/) VGA / PS/2 library

## License

GNU GPL v2. See [LICENSE](LICENSE).
