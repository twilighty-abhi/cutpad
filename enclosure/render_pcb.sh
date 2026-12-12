#!/bin/sh
# Exports the Pebble case for the CUTPAD PCB (cutpad_pebble_pcb.scad) and its preview images.
# Run ../hardware/pcb/build.sh first if the board changed: it rewrites cutpad_pcb_geometry.scad.
cd "$(dirname "$0")"
S=cutpad_pebble_pcb.scad
mkdir -p stl/pcb renders/pcb
for p in top bottom knob; do openscad --backend manifold -D "part=\"$p\"" -o stl/pcb/cutpad_$p.stl $S; done
r() { name=$1; shift; openscad --backend manifold --imgsize=1200,900 --colorscheme=Tomorrow "$@" -o renders/pcb/$name.png $S; }
r preview  -D 'part="preview"'  --camera=0,40,20,55,0,20,290
r back     -D 'part="preview"'  --camera=0,50,25,70,0,160,260
r exploded -D 'part="exploded"' --camera=0,40,45,60,0,25,360
