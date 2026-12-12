#!/bin/sh
# Builds the CUTPAD PCB: place parts, autoroute (Freerouting), pour ground, check, and export
# the fabrication files and renders. Needs KiCad 10 and the Freerouting CLI:
#   FREEROUTING=/path/to/freerouting-cli ./build.sh
set -e
cd "$(dirname "$0")"
KICAD=${KICAD:-/Applications/KiCad/KiCad.app/Contents}
PY=$KICAD/Frameworks/Python.framework/Versions/Current/bin/python3
CLI=$KICAD/MacOS/kicad-cli
FR=${FREEROUTING:?set FREEROUTING to the freerouting-cli binary}
mkdir -p build fab renders
q() { grep -v "stdpbase.cpp" || true; }

"$PY" gen_pcb.py place 2>&1 | q
"$FR" -de build/cutpad.dsn -do build/cutpad.ses -mp 30 >build/freerouting.log 2>&1
grep -o "final score: [^,]*, final.*\|0 unrouted and 0 violations" build/freerouting.log | tail -1
"$PY" gen_pcb.py finish build/cutpad.ses 2>&1 | q
rm -f cutpad_unrouted.kicad_pcb

"$CLI" pcb drc --severity-all --refill-zones --save-board -o build/drc.rpt cutpad.kicad_pcb | tail -2

rm -rf fab/gerbers && mkdir -p fab/gerbers
"$CLI" pcb export gerbers --no-protel-ext -l F.Cu,B.Cu,F.Paste,B.Paste,F.SilkS,B.SilkS,F.Mask,B.Mask,Edge.Cuts \
    -o fab/gerbers/ cutpad.kicad_pcb >/dev/null
"$CLI" pcb export drill --format excellon --excellon-separate-th --generate-map --map-format gerberx2 \
    -o fab/gerbers/ cutpad.kicad_pcb >/dev/null
rm -f fab/cutpad_gerbers.zip && (cd fab/gerbers && zip -q ../cutpad_gerbers.zip *)
"$CLI" pcb export pdf --mode-single -l F.Cu,F.SilkS,Edge.Cuts -o fab/cutpad_top.pdf cutpad.kicad_pcb >/dev/null
"$CLI" pcb export pdf --mode-single -l B.Cu,B.SilkS,Edge.Cuts --mirror -o fab/cutpad_bottom.pdf cutpad.kicad_pcb >/dev/null

for side in top bottom; do
  "$CLI" pcb render --side $side --quality high --width 1600 --height 1300 --background opaque \
      -o renders/pcb_$side.png cutpad.kicad_pcb >/dev/null
done
echo "done: cutpad.kicad_pcb, fab/cutpad_gerbers.zip, renders/"
