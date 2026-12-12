// CUTPAD "Pebble" case for the CUTPAD PCB (../hardware/pcb).
// Same look as cutpad_pebble.scad. The board sits in a pocket under the faceplate, the encoder
// stands on the board, and the USB-C port moves to a notch at the top of the back wall.
// Export: openscad --backend manifold -D 'part="top"' -o stl/pcb/cutpad_top.stl cutpad_pebble_pcb.scad
include <cutpad_pebble.scad>

mount      = "pcb";
// The encoder body now stands 1.5 mm above the top: the knob's underside is hollowed over it,
// and the knob is 1 mm taller so the bore for a 15 mm shaft keeps a 2 mm roof.
knob_skirt = 4.4;
