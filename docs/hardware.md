# Hardware

CUTPAD can be hand-wired, with everything connected directly to a Seeed Studio XIAO RP2040, or built on the [CUTPAD PCB](../hardware/pcb/README.md). The board fits the Pebble case and uses the same pins, so the firmware is the same either way.

## Bill of materials

| Qty | Part | Notes |
|---|---|---|
| 1 | Seeed Studio XIAO RP2040 | Has the onboard RGB NeoPixel the firmware uses. |
| 6 | MX-style mechanical switches | Any MX-compatible switch. |
| 6 | Keycaps | 1u. Blank caps suit the OLED labels. |
| 1 | EC11 rotary encoder with push switch | The common 5-pin type (A, C, B on one side; two switch pins on the other). |
| 1 | Knob for the encoder | Fits a 6 mm D-shaft or knurled shaft, depending on your encoder. |
| 1 | SSD1306 0.96" OLED, 128×64, I2C | 4-pin module (GND, VCC, SCL, SDA) at address 0x3C. |
| – | Hook-up wire | 26–30 AWG silicone or solid-core wire. |
| 1 | USB-C cable with data | Charge-only cables won't work. |
| – | Optional: case, [PCB](../hardware/pcb/README.md) | No diodes are needed: each switch has its own pin. |

## Pinout

All switches are **active-low**: one leg goes to a GPIO pin, the other to **GND**. The firmware turns on the RP2040's internal pull-ups, so no resistors are needed.

| Function | XIAO pin | Other side |
|---|---|---|
| Key B1 | D10 | GND |
| Key B2 | D9 | GND |
| Key B3 | D8 | GND |
| Key B4 | D3 | GND |
| Key B5 | D6 | GND |
| Key B6 | D7 | GND |
| Encoder A | D0 | Encoder C (common) to GND |
| Encoder B | D1 | Encoder C (common) to GND |
| Encoder push | D2 | GND |
| OLED SDA | D4 (SDA) | |
| OLED SCL | D5 (SCL) | |
| OLED VCC | 3V3 | |
| OLED GND | GND | |
| NeoPixel | onboard | nothing to wire |

The OLED runs on I2C at 400 kHz, address **0x3C**. Some modules ship set to 0x3D; change the address jumper or edit `device_address` in `firmware/code.py`.

## Wiring diagram

![CutPad wiring diagram](images/wiring.png)

([SVG version](images/wiring.svg)). The same connections as text:

```
                      Seeed XIAO RP2040 (top view, USB-C up)
                            ┌───────[USB-C]───────┐
     Encoder A ─────────────┤ D0              5V  ├
     Encoder B ─────────────┤ D1             GND  ├──── GND bus (all switches, encoder C, OLED GND)
  Encoder push ─────────────┤ D2             3V3  ├──── OLED VCC
        Key B4 ─────────────┤ D3         D10/MOSI ├──── Key B1
      OLED SDA ─────────────┤ D4/SDA     D9/MISO  ├──── Key B2
      OLED SCL ─────────────┤ D5/SCL     D8/SCK   ├──── Key B3
        Key B5 ─────────────┤ D6/TX      D7/RX    ├──── Key B6
                            └─────────────────────┘

  Each key:      GPIO ──[ switch ]── GND
  Encoder:       A ── D0,  B ── D1,  C (middle pin) ── GND
                 push switch: one pin ── D2, other pin ── GND
  OLED module:   GND ── GND,  VCC ── 3V3,  SCL ── D5,  SDA ── D4
```

If the knob turns the wrong way, swap the wires on D0 and D1.

## Key layout

The keys sit in a 3×2 grid, numbered row by row. The OLED shows their labels in the same order, and the app, the CLI and `profiles.json` all use this numbering (slots 1–6 in the app and CLI, B1..B6 in the spec).

```
  ┌──────────────── OLED ────────────────┐   ( knob )
  │ PROFILE                   *KNOB LABEL│    turn / tap / hold + turn
  │              BIG TEXT                │
  │   B1          B2          B3         │
  │   B4          B5          B6         │
  └──────────────────────────────────────┘

        ┌────┐   ┌────┐   ┌────┐
        │ B1 │   │ B2 │   │ B3 │
        └────┘   └────┘   └────┘
        ┌────┐   ┌────┐   ┌────┐
        │ B4 │   │ B5 │   │ B6 │
        └────┘   └────┘   └────┘
```

## Assembly tips

- **Test before you close the case.** Flash the firmware (see [firmware.md](firmware.md)) as soon as the OLED is wired. Then add the keys one at a time; the app's Device pane logs each press as a raw key event (`EV KEY <n> DOWN`).
- **Use one GND bus.** Daisy-chain a single ground wire across all six switches, the encoder's common pin and its switch, then run it to a GND pad.
- **Keep I2C wires short.** Long, loose SDA/SCL wires are the usual cause of a blank or glitchy screen.
- **Tin first.** Pre-tin the XIAO pads and switch legs; the XIAO's castellated pads are small and heat up quickly.
- **Mind the encoder pins.** On most EC11s the three-pin side is A, C (common, middle), B. Check your part's datasheet.
- **Reset and boot buttons.** Leave the XIAO's BOOT and RESET buttons reachable, or plan a hole in the case: you need BOOT to install or update CircuitPython.
- **Case.** Any case that holds six MX switches in a 3×2 grid at 19.05 mm spacing, the encoder and a 0.96" OLED window will do. Designs and photos of builds are welcome as contributions.
