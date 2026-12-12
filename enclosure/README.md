# CUTPAD enclosure

**Pebble**: a two-part 3D-printed case for CUTPAD, tilted 18° toward you, with big rounded corners,
floating keys and a 30 mm jog-wheel knob. It holds 6 MX switches, one EC11 encoder, a 0.96" 128×64
OLED mounted flush with the top, and a Seeed XIAO RP2040.

![Assembled](renders/preview.png)

| | |
|---|---|
| ![Exploded](renders/exploded.png) | ![Section](renders/cutaway.png) |
| ![Top](renders/top.png) | ![Side](renders/side.png) |

- **Size:** 100 × 95 mm footprint. The shell is 11 mm tall at the front and 42 mm at the back, plus a 7 mm faceplate.
- **Layout:** the knob is top-left, the screen top-right, and the six keys sit in a 3×2 grid below them. The keys are B1 B2 B3 on the top row and B4 B5 B6 on the bottom row, matching the firmware.
- **Floating keys:** the switches clip into the top surface, so the keycaps float above a flat plate. The knob sits on the surface too.
- **Screen:** the module goes in from below. Its glass comes up through a glass-sized opening and ends flush with the top, and the faceplate around it covers the PCB.
- **Edges:** 26 mm corners and a 6 mm rounded top edge. The edge is a quarter round blended into a 45° chamfer, so the faceplate prints face-down cleanly.
- **Lid:** four magnets hold the faceplate on, so there are no screws. Two tabs under the faceplate key into matching slots in the front and back rims of the shell (0.2 mm clearance), and the rim is thickened inside at the slots.
- **USB:** the XIAO slides into rails against the back wall, with its USB-C port at a 13 × 8 mm opening.

## Files

| File | What |
|---|---|
| `cutpad_pebble.scad` | The final design. It includes `cutpad_case.scad` and only sets the design choices (style, corners, tilt, knob). |
| `cutpad_case.scad` | Parametric OpenSCAD source with every dimension as a named parameter. Open it in OpenSCAD and use the Customizer. |
| `stl/cutpad_top.stl` | Faceplate, placed face-down for printing |
| `stl/cutpad_bottom.stl` | Shell, upright |
| `stl/cutpad_knob.stl` | Jog knob for a 6 mm D-shaft, upright |
| `stl/cutpad_oled_test.stl` | Screen fit test (confirmed to fit) |
| `cutpad_pebble_pcb.scad`, `stl/pcb/`, `render_pcb.sh` | The case for the CUTPAD PCB (see below) |
| `render_final.sh` | Re-exports the three STLs and the images above (OpenSCAD 2025 or newer) |
| `render/` | Realistic product render for the main README (`docs/images/cutpad-render.png`): `render/render.sh` exports the parts with OpenSCAD (`parts.scad`) and renders `render.html` (Three.js, physically based materials, soft shadows, the real OLED UI) in headless Chrome. Needs internet for Three.js. |
| `stl/styles/`, `renders/styles/`, `renders/variants/`, `renders/soft/`, `renders/knobs/` | Earlier design options; `render_variants.sh` re-renders them |

`part` can be `top`, `bottom`, `knob`, `preview`, `exploded`, `cutaway` (with `cut_x`), `parts`,
`knobs` (a lineup of knob styles) or `oled_test`.

## PCB version

[`cutpad_pebble_pcb.scad`](cutpad_pebble_pcb.scad) is the same case for the
[CUTPAD PCB](../hardware/pcb/README.md). The board sits in a 2 mm pocket under the faceplate
and is held by three M2 screws. The encoder stands on the board, with its body under the knob,
and the USB-C port moves to a notch at the top of the back wall. Its STLs are in `stl/pcb/` and
its renders in `renders/pcb/`, and `render_pcb.sh` re-exports both. In `cutpad_case.scad` this
is `mount = "pcb"`. The board outline and screw positions come from `cutpad_pcb_geometry.scad`,
which the PCB generator writes.

![PCB version, from the back](renders/pcb/back.png)

## Design options

`cutpad_case.scad` can also make other looks:

- **Faceplate style** (`top_style`): `well` keeps the keys and knob in recessed wells, `floating` is a flat top with floating keys, and `deck` has a raised rim around a recessed deck.
- **Shape:** `corner_r`, `edge_r`, `tilt`, `front_h` and the layout positions.
- **Knob** (`knob_style`): `fluted`, `knurled`, `jog`, `jog_low`, `jog_big`, `jog_band`, `jog_rim`, `jog_cone`, `skirted`, `faceted` and `ringed`.

## Parts

- 6 × MX-style switches and 1u keycaps
- 1 × EC11 rotary encoder with a 6 mm D-shaft and M7 bushing, plus its nut and washer
- 1 × 0.96" SSD1306 I2C OLED module (PCB about 27.3 × 27.8 mm, glass 26.7 × 19.3 × 1.4 mm)
- 1 × Seeed XIAO RP2040
- 8 × 6 × 3 mm neodymium magnets (4 in the shell, 4 in the faceplate; check the polarity)
- 4 × 10 mm rubber bumpers (optional)

## Printing

| Part | Orientation | Notes |
|---|---|---|
| Faceplate | Face down (as exported) | The visible face comes out smooth from the bed. No supports: the edge never overhangs more than 45°, and the key area and screen cover are the first layers. |
| Shell | Upright (as exported) | No supports. The USB opening bridges 13 mm. |
| Knob | Upright (as exported) | No supports. The dished top and finger dimple print on top; the shaft bore and nut recess are underneath. |

PLA, PETG or ASA all work. Use 0.2 mm layers, 3 walls and 15–20 % infill. For the two-tone
look, print the shell and the faceplate in different colours.

## Assembly

1. **Magnets:** glue them into the shell's posts and the faceplate's pockets. Before the glue sets, check that the two sets attract.
2. **OLED:** from below, press the module into its pocket until the glass is flush with the top. Fix it with a dab of hot glue or Kapton tape on the back.
3. **Switches:** clip them into the plate from the top.
4. **Encoder:** drop the hex nut into the hex pocket on top, next to the screen's left side, where the knob will go. Hold it there with a finger, then screw the encoder up into it from below by turning the encoder body; its pocket underneath is round so it can turn. Snug it, don't force it. The pocket stops the nut from turning, so the knob can never loosen it. Press the knob on, leaving a small gap above the top.
5. **Wiring:** solder to the XIAO following [../docs/hardware.md](../docs/hardware.md).
6. **XIAO:** slide it into the rails, USB-C first, against the back wall.
7. **Close:** lower the faceplate so its two tabs drop into the slots in the front and back rims. The magnets hold it.

## Encoder nut and knob height

![Nut pocket](renders/nut_pocket.png)

The EC11's hex nut sits in a hex pocket 2.25 mm deep in the top, a little below the surface. The
hex stops the nut from turning, and the knob's underside is flat with a recess for the bushing, so
it never touches the nut. The pocket assumes a 10 mm nut (across the flats) 2 mm thick. If yours
differs, set `nut_af` and `nut_t`. A 9.5 mm nut still fits, with 0.5 mm of play.

The encoder clamps to a 1.5 mm panel 3.75 mm below the top surface. The shaft length on EC11 data
sheets is measured from that mounting face, and the knob bore is 11 mm deep:

- **15 mm shaft:** the knob sits right on the top. Push it on only far enough to leave a 1 mm gap.
- **20 mm shaft:** the knob would sit about 5 mm up. Trim about 4 mm off the shaft.

Print the knob first to check the D-shaft fit (`shaft_d`, `shaft_flat`).

## Credits

Switch cutouts (14.1 mm at 19.2 mm pitch in a 1.5 mm plate), the encoder bushing hole, the
magnet pockets and the wall and floor thicknesses were measured from the STL files of the
[3x3 Control Pad](https://github.com/amirmun99/3x3-Control-Pad) case, which this build was
first housed in. The layout, tilted shell, flush screen mount, XIAO cradle and knobs are new.
