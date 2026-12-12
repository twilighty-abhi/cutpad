"""Generate the CUTPAD PCB (cutpad.kicad_pcb) from the case's layout.

Run with KiCad's own Python (see build.sh). Every position is in the case's "plate space"
(enclosure/cutpad_case.scad): millimetres, X to the right, Y away from the user, origin at the
centre of the faceplate. The board sits in a pocket under the faceplate, components on top except
the XIAO, which hangs underneath with its USB-C port toward the back.

Steps:
  python gen_pcb.py place          -> cutpad_unrouted.kicad_pcb + cutpad.dsn (for Freerouting)
  python gen_pcb.py finish <ses>   -> cutpad.kicad_pcb with the routes, ground pours and checks

The pin map is the hand-wired one (docs/hardware.md), so the firmware needs no change.
"""
import math
import os
import sys

import pcbnew
from pcbnew import VECTOR2I, FromMM

HERE = os.path.dirname(os.path.abspath(__file__))
FP_DIR = os.environ.get(
    "KICAD_FP_DIR", "/Applications/KiCad/KiCad.app/Contents/SharedSupport/footprints")
SCAD_OUT = os.path.join(HERE, "..", "..", "enclosure", "cutpad_pcb_geometry.scad")

# ---------------------------------------------------------------- layout (plate space, mm)
# These match cutpad_pebble.scad; change them together.
SW_PITCH = 19.2
SW_CENTER = (0.0, -19.0)
ENC = (-24.0, 27.0)
OLED = (19.0, 27.0)                     # centre of the OLED module's PCB
OLED_PIN_Y = OLED[1] + 27.8 / 2 - 1.5   # its 4-pin header, along the edge away from the user
BOARD_X = 32.0                          # board spans -32..32
BOARD_Y = (-38.0, 44.5)                 # front and back edges
BOARD_R = 4.0                           # corner radius
XIAO_C = (0.0, BOARD_Y[1] - 0.5 - 21 / 2)  # XIAO board centre; its back edge 0.5 mm inside ours
XIAO_USB_FACE_Y = XIAO_C[1] + 21 / 2 + 1.3  # the USB-C receptacle sticks out ~1.3 mm
HOLES = [(-28.0, 8.0), (28.0, 8.0), (-13.5, 41.5)]  # M2 screws into the faceplate

# Keys B1..B6 row by row from the top-left (as on the OLED), and their XIAO pins
KEYS = [("B1", 0, 1, "D10"), ("B2", 1, 1, "D9"), ("B3", 2, 1, "D8"),
        ("B4", 0, 0, "D3"), ("B5", 1, 0, "D6"), ("B6", 2, 0, "D7")]

# XIAO pins, top view (components up, USB-C at the top): left column D0..D6 from the USB end,
# right column 5V GND 3V3 D10 D9 D8 D7. Pitch 2.54, rows 15.24 apart.
XIAO_LEFT = ["D0", "D1", "D2", "D3", "D4", "D5", "D6"]
XIAO_RIGHT = ["5V", "GND", "3V3", "D10", "D9", "D8", "D7"]
XIAO_NET = {"D0": "ENC_A", "D1": "ENC_B", "D2": "ENC_SW", "D3": "B4", "D4": "SDA",
            "D5": "SCL", "D6": "B5", "D7": "B6", "D8": "B3", "D9": "B2", "D10": "B1",
            "GND": "GND", "3V3": "+3V3", "5V": "+5V"}

ORIGIN = (150.0, 100.0)  # where plate (0, 0) lands on the KiCad sheet


def P(x, y):
    """Plate space -> KiCad board coordinates (KiCad's Y points down)."""
    return VECTOR2I(FromMM(ORIGIN[0] + x), FromMM(ORIGIN[1] - y))


def mm(v):
    return FromMM(v)


# ---------------------------------------------------------------- board helpers
def new_board():
    board = pcbnew.BOARD()
    board.SetCopperLayerCount(2)
    ds = board.GetDesignSettings()
    ds.SetBoardThickness(mm(1.6))
    ds.m_TrackMinWidth = mm(0.2)
    ds.m_MinClearance = mm(0.2)
    ds.m_ViasMinSize = mm(0.6)
    ds.m_MinThroughDrill = mm(0.3)
    ds.m_CopperEdgeClearance = mm(0.5)
    nc = ds.m_NetSettings.GetDefaultNetclass()
    nc.SetTrackWidth(mm(0.3))
    nc.SetClearance(mm(0.25))
    nc.SetViaDiameter(mm(0.7))
    nc.SetViaDrill(mm(0.35))
    return board


def add_net(board, name):
    net = pcbnew.NETINFO_ITEM(board, name)
    board.Add(net)
    return net


def load_fp(lib, name):
    fp = pcbnew.FootprintLoad(os.path.join(FP_DIR, lib + ".pretty"), name)
    if fp is None:
        sys.exit(f"footprint not found: {lib}:{name}")
    return fp


def place(board, fp, ref, value, pos, rot=0.0):
    fp.SetReference(ref)
    fp.SetValue(value)
    fp.SetPosition(pos)
    fp.SetOrientationDegrees(rot)
    board.Add(fp)
    return fp


def centre_of(pads):
    return [VECTOR2I(sum(p.GetPosition().x for p in pads) // len(pads),
                     sum(p.GetPosition().y for p in pads) // len(pads))]


def move_to(fp, ref_pts, target):
    """Shift a footprint so that ref_pts[0] lands on target."""
    r = ref_pts[0]
    fp.Move(VECTOR2I(target.x - r.x, target.y - r.y))


def pad(fp, number):
    return [p for p in fp.Pads() if p.GetNumber() == number]


def seg(board, a, b, layer, width=0.15):
    s = pcbnew.PCB_SHAPE(board)
    s.SetShape(pcbnew.SHAPE_T_SEGMENT)
    s.SetStart(a)
    s.SetEnd(b)
    s.SetLayer(layer)
    s.SetWidth(mm(width))
    board.Add(s)


def arc(board, start, mid, end, layer, width=0.15):
    s = pcbnew.PCB_SHAPE(board)
    s.SetShape(pcbnew.SHAPE_T_ARC)
    s.SetArcGeometry(start, mid, end)
    s.SetLayer(layer)
    s.SetWidth(mm(width))
    board.Add(s)


def text(board, s, x, y, layer, size=1.0, rot=0, bold=False, mirror=False):
    t = pcbnew.PCB_TEXT(board)
    t.SetText(s)
    t.SetPosition(P(x, y))
    t.SetLayer(layer)
    t.SetTextSize(VECTOR2I(mm(size), mm(size)))
    t.SetTextThickness(mm(size * (0.2 if bold else 0.15)))
    t.SetTextAngleDegrees(rot)
    if mirror:
        t.SetMirrored(True)
    board.Add(t)


def board_outline_pts(n_arc=8):
    """Rounded rectangle, counter-clockwise in plate space, as a point list (for the case)."""
    x0, x1, y0, y1, r = -BOARD_X, BOARD_X, BOARD_Y[0], BOARD_Y[1], BOARD_R
    pts = []
    for cx, cy, a0 in [(x1 - r, y0 + r, -90), (x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90),
                       (x0 + r, y0 + r, 180)]:
        for i in range(n_arc + 1):
            a = math.radians(a0 + 90 * i / n_arc)
            pts.append((round(cx + r * math.cos(a), 3), round(cy + r * math.sin(a), 3)))
    return pts


def draw_outline(board):
    x0, x1, y0, y1, r = -BOARD_X, BOARD_X, BOARD_Y[0], BOARD_Y[1], BOARD_R
    L = pcbnew.Edge_Cuts
    seg(board, P(x0 + r, y0), P(x1 - r, y0), L, 0.1)
    seg(board, P(x1, y0 + r), P(x1, y1 - r), L, 0.1)
    seg(board, P(x1 - r, y1), P(x0 + r, y1), L, 0.1)
    seg(board, P(x0, y1 - r), P(x0, y0 + r), L, 0.1)
    k = r * (1 - math.sqrt(0.5))
    arc(board, P(x1 - r, y0), P(x1 - k, y0 + k), P(x1, y0 + r), L, 0.1)
    arc(board, P(x1, y1 - r), P(x1 - k, y1 - k), P(x1 - r, y1), L, 0.1)
    arc(board, P(x0 + r, y1), P(x0 + k, y1 - k), P(x0, y1 - r), L, 0.1)
    arc(board, P(x0, y0 + r), P(x0 + k, y0 + k), P(x0 + r, y0), L, 0.1)


def xiao_footprint(board):
    """Seeed XIAO (RP2040), built top view and then flipped to the bottom of the board.

    Each pin has a plated hole (for pin headers) plus a pad reaching out past the XIAO's edge,
    so it can also be soldered flat by its castellated edges.
    """
    fp = pcbnew.FOOTPRINT(board)
    fp.SetFPID(pcbnew.LIB_ID("cutpad", "Seeed_XIAO_SMD_THT"))
    for col, names in ((-1, XIAO_LEFT), (1, XIAO_RIGHT)):
        for i, name in enumerate(names):
            x = col * 7.62
            y = -7.62 + i * 2.54            # footprint Y down: the USB end is at the top
            th = pcbnew.PAD(fp)
            th.SetNumber(name)
            th.SetAttribute(pcbnew.PAD_ATTRIB_PTH)
            th.SetShape(pcbnew.PAD_SHAPE_CIRCLE)
            th.SetSize(VECTOR2I(mm(1.7), mm(1.7)))
            th.SetDrillSize(VECTOR2I(mm(1.0), mm(1.0)))
            th.SetLayerSet(pcbnew.PAD.PTHMask())
            th.SetFPRelativePosition(VECTOR2I(mm(x), mm(y)))
            fp.Add(th)
            smd = pcbnew.PAD(fp)
            smd.SetNumber(name)
            smd.SetAttribute(pcbnew.PAD_ATTRIB_SMD)
            smd.SetShape(pcbnew.PAD_SHAPE_ROUNDRECT)
            smd.SetRoundRectRadiusRatio(0.25)
            smd.SetSize(VECTOR2I(mm(2.6), mm(1.5)))
            smd.SetLayerSet(pcbnew.PAD.SMDMask())
            smd.SetFPRelativePosition(VECTOR2I(mm(col * 8.75), mm(y)))
            fp.Add(smd)
    # outline, USB-C and pin-1 marks (they end up on the bottom silkscreen)
    w, h = 17.8 / 2, 21 / 2

    def fline(a, b, layer, width=0.12):
        s = pcbnew.PCB_SHAPE(fp)
        s.SetShape(pcbnew.SHAPE_T_SEGMENT)
        s.SetStart(VECTOR2I(mm(a[0]), mm(a[1])))
        s.SetEnd(VECTOR2I(mm(b[0]), mm(b[1])))
        s.SetLayer(layer)
        s.SetWidth(mm(width))
        fp.Add(s)

    for a, b in [((-w, -h), (w, -h)), ((w, h), (-w, h))]:
        fline(a, b, pcbnew.F_SilkS)
    for x in (-w, w):   # side lines stop short of the pads
        fline((x, -h), (x, -8.9), pcbnew.F_SilkS)
        fline((x, 8.9), (x, h), pcbnew.F_SilkS)
    # USB-C receptacle, just inside the end of the XIAO
    for a, b in [((-4.5, -h + 1.6), (4.5, -h + 1.6)), ((-4.5, -h + 1.6), (-4.5, -h)),
                 ((4.5, -h + 1.6), (4.5, -h))]:
        fline(a, b, pcbnew.F_SilkS)
    cw, ch = 10.4, h + 1.8
    for a, b in [((-cw, -ch), (cw, -ch)), ((cw, -ch), (cw, ch)), ((cw, ch), (-cw, ch)),
                 ((-cw, ch), (-cw, -ch))]:
        fline(a, b, pcbnew.F_CrtYd, 0.05)
    fab = [((-w, -h), (w, -h)), ((w, -h), (w, h)), ((w, h), (-w, h)), ((-w, h), (-w, -h))]
    for a, b in fab:
        fline(a, b, pcbnew.F_Fab, 0.1)
    fp.SetReference("U1")
    fp.SetValue("Seeed XIAO RP2040")
    fp.Reference().SetVisible(False)
    fp.Value().SetVisible(False)
    board.Add(fp)
    fp.SetPosition(P(*XIAO_C))
    fp.Flip(fp.GetPosition(), pcbnew.FLIP_DIRECTION_LEFT_RIGHT)
    return fp


# ---------------------------------------------------------------- build
def build():
    board = new_board()
    nets = {}
    for n in ["GND", "+3V3", "+5V", "SDA", "SCL", "ENC_A", "ENC_B", "ENC_SW",
              "B1", "B2", "B3", "B4", "B5", "B6"]:
        nets[n] = add_net(board, n)

    draw_outline(board)

    # switches
    for ref, c, r, _pin in KEYS:
        cx = SW_CENTER[0] + (c - 1) * SW_PITCH
        cy = SW_CENTER[1] + (r - 0.5) * SW_PITCH
        fp = load_fp("Button_Switch_Keyboard", "SW_Cherry_MX_1.00u_PCB")
        place(board, fp, "SW" + ref[1], ref, P(cx, cy))
        big = max((p for p in fp.Pads() if p.GetNumber() == ""), key=lambda p: p.GetDrillSize().x)
        move_to(fp, [big.GetPosition()], P(cx, cy))   # centre post hole = switch centre
        for p in pad(fp, "1"):
            p.SetNet(nets["GND"])
        for p in pad(fp, "2"):
            p.SetNet(nets[ref])
        fp.Reference().SetVisible(False)
        text(board, ref, cx, cy - 4.6, pcbnew.F_SilkS, 1.2, bold=True)

    # encoder, turned so its pin rows run across the board
    enc = load_fp("Rotary_Encoder", "RotaryEncoder_Alps_EC11E-Switch_Vertical_H20mm")
    place(board, enc, "SW7", "EC11 encoder", P(*ENC), 90)
    move_to(enc, centre_of(pad(enc, "MP")), P(*ENC))   # the two mounting tabs straddle the shaft
    enc_net = {"A": "ENC_A", "B": "ENC_B", "C": "GND", "S1": "ENC_SW", "S2": "GND", "MP": "GND"}
    for p in enc.Pads():
        if p.GetNumber() in enc_net:
            p.SetNet(nets[enc_net[p.GetNumber()]])
    enc.Reference().SetVisible(False)

    # OLED header: GND VCC SCL SDA from left to right, seen from the top
    oled = load_fp("Connector_PinHeader_2.54mm", "PinHeader_1x04_P2.54mm_Vertical")
    place(board, oled, "J1", "OLED", P(OLED[0] - 3.81, OLED_PIN_Y), 90)
    for p, n in zip(sorted(oled.Pads(), key=lambda p: int(p.GetNumber())),
                    ["GND", "+3V3", "SCL", "SDA"]):
        p.SetNet(nets[n])
        # slotted holes: +-0.5 mm of play along Y, since OLED modules differ a little
        p.SetDrillShape(pcbnew.PAD_DRILL_SHAPE_OBLONG)
        p.SetShape(pcbnew.PAD_SHAPE_OVAL)
        p.SetDrillSize(VECTOR2I(mm(1.0), mm(2.0)))
        p.SetSize(VECTOR2I(mm(1.7), mm(2.8)))
        p.SetOrientationDegrees(0)
    oled.Reference().SetVisible(False)
    oled.Value().SetVisible(False)
    oled.Models().clear()   # no header plastic: the module's pins go straight through

    # fix any rotation the header's pads picked up (they must stay slotted along plate Y)
    for p in oled.Pads():
        p.SetOrientationDegrees(0)
    for g in list(oled.GraphicalItems()):   # its outline would run over the bigger slotted pads
        if g.GetLayer() == pcbnew.F_SilkS:
            oled.Remove(g)
    pad(oled, "1")[0].SetLocalZoneConnection(pcbnew.ZONE_CONNECTION_FULL)
    x0, x1 = OLED[0] - 3.81 - 1.6, OLED[0] + 3.81 + 1.6
    y0, y1 = OLED_PIN_Y - 2.0, OLED_PIN_Y + 2.0
    for a, b in [((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))]:
        seg(board, P(*a), P(*b), pcbnew.F_SilkS, 0.12)

    xiao = xiao_footprint(board)
    for p in xiao.Pads():
        p.SetNet(nets[XIAO_NET[p.GetNumber()]])

    for i, (hx, hy) in enumerate(HOLES):
        h = load_fp("MountingHole", "MountingHole_2.2mm_M2")
        place(board, h, f"H{i + 1}", "M2", P(hx, hy))
        h.Reference().SetVisible(False)
        h.Value().SetVisible(False)

    # no vias under the XIAO: it sits flat on the bottom of the board
    ka = pcbnew.ZONE(board)
    ka.SetIsRuleArea(True)
    ka.SetDoNotAllowVias(True)
    ka.SetDoNotAllowTracks(False)
    ka.SetDoNotAllowPads(False)
    ka.SetDoNotAllowZoneFills(False)
    ka.SetDoNotAllowFootprints(False)
    ka.SetLayerSet(pcbnew.LSET.AllCuMask())
    ol = ka.Outline()
    ol.NewOutline()
    for x, y in [(-9.4, -10.8), (9.4, -10.8), (9.4, 10.8), (-9.4, 10.8)]:
        ol.Append(P(XIAO_C[0] + x, XIAO_C[1] + y))
    board.Add(ka)

    silk(board)
    return board


def silk(board):
    F, B = pcbnew.F_SilkS, pcbnew.B_SilkS
    text(board, "CUTPAD", 0, 3.6, F, 2.0, bold=True)
    text(board, "v1.0  2026-12", 0, 0.8, F, 1.0)
    for x, lab in zip([-3.81, -1.27, 1.27, 3.81], ["GND", "VCC", "SCL", "SDA"]):
        text(board, lab, OLED[0] + x, OLED_PIN_Y - 3.9, F, 0.8, rot=90)
    text(board, "OLED: pins only, spacer off", OLED[0], OLED_PIN_Y - 7.4, F, 0.8)
    text(board, "EC11", ENC[0], ENC[1] - 9.6, F, 1.0, bold=True)
    # bottom
    text(board, "XIAO RP2040", XIAO_C[0], XIAO_C[1] + 2, B, 1.0, bold=True, mirror=True)
    text(board, "parts down", XIAO_C[0], XIAO_C[1] - 0.2, B, 0.9, mirror=True)
    text(board, "USB-C to back", XIAO_C[0], XIAO_C[1] - 2.2, B, 0.9, mirror=True)
    text(board, "CUTPAD", 0, 16.0, B, 2.0, bold=True, mirror=True)
    text(board, "github.com/twilighty-abhi/cutpad", 0, 12.8, B, 1.0, mirror=True)


def add_ground_pours(board):
    gnd = board.FindNet("GND")
    for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
        z = pcbnew.ZONE(board)
        z.SetLayer(layer)
        z.SetNet(gnd)
        z.SetLocalClearance(mm(0.3))
        z.SetMinThickness(mm(0.25))
        z.SetPadConnection(pcbnew.ZONE_CONNECTION_THERMAL)
        z.SetThermalReliefGap(mm(0.4))
        z.SetThermalReliefSpokeWidth(mm(0.4))
        z.SetIslandRemovalMode(pcbnew.ISLAND_REMOVAL_MODE_ALWAYS)
        ol = z.Outline()
        ol.NewOutline()
        for x, y in board_outline_pts(4):
            ol.Append(P(x, y))
        board.Add(z)
    pcbnew.ZONE_FILLER(board).Fill(board.Zones())


def write_scad_geometry():
    pts = ", ".join(f"[{x}, {y}]" for x, y in board_outline_pts())
    holes = ", ".join(f"[{x}, {y}]" for x, y in HOLES)
    with open(SCAD_OUT, "w") as f:
        f.write(
            "// CUTPAD PCB geometry for the case, in plate space (mm).\n"
            "// Written by hardware/pcb/gen_pcb.py: edit that file, not this one.\n"
            f"pcb_outline = [{pts}];\n"
            f"pcb_holes = [{holes}];\n"
            f"pcb_xiao = [{XIAO_C[0]}, {XIAO_C[1]}];   // XIAO board centre, under the PCB\n"
            f"pcb_usb_face_y = {round(XIAO_USB_FACE_Y, 2)};   // front face of its USB-C port\n")


def main():
    step = sys.argv[1] if len(sys.argv) > 1 else "place"
    if step == "place":
        board = build()
        board.Save(os.path.join(HERE, "cutpad_unrouted.kicad_pcb"))
        if not pcbnew.ExportSpecctraDSN(board, os.path.join(HERE, "build", "cutpad.dsn")):
            sys.exit("DSN export failed")
        write_scad_geometry()
        print("placed; DSN written")
    elif step == "finish":
        board = pcbnew.LoadBoard(os.path.join(HERE, "cutpad_unrouted.kicad_pcb"))
        if not pcbnew.ImportSpecctraSES(board, sys.argv[2]):
            sys.exit("SES import failed")
        add_ground_pours(board)
        board.Save(os.path.join(HERE, "cutpad.kicad_pcb"))
        print("routed board saved")


if __name__ == "__main__":
    main()
