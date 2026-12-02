"""Exercise electrical names and their physical locations after translations."""
import os
from pathlib import Path
import shlex
import subprocess
import sys
from collections import Counter

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "common"))
from gdslib import boundary, i2, i4, library, rec, sref, structure, text

magic, root, work = sys.argv[1:]
work = Path(work)
rc = str(Path(root) / "sky130A/libs.tech/magic/sky130A.magicrc")


def layout(dx, dy, child_dx, child_dy, edit):
    # Move the geometry in the child definition independently of its instance.
    # The inverse displacement of the instance leaves the same physical layout.
    def child_rect(x1, y1, x2, y2, metal):
        return boundary(x1 + child_dx, y1 + child_dy,
                        x2 + child_dx, y2 + child_dy, layer=metal)

    leaf = child_rect(0, 0, 6000, 400, 68)
    leaf += child_rect(1000, 1000, 5000, 1450, 68)
    leaf += child_rect(600, -200, 4400 if edit else 5400, 1650, 69)
    # Occupy the first generated prefix with real labels, including a name
    # that looks like a generated node after SPICE trims its trailing '#'.
    # An isolated right-hand split tile must retain its side in the name.
    points = [(4800, 2370), (5400, 2370), (5400, 1770), (4800, 2370)]
    coords = [v for x, y in points for v in (x + child_dx, y + child_dy)]
    leaf += (rec(0x08, 0) + rec(0x0d, 2, i2(68)) + rec(0x0e, 2, i2(20)) +
             rec(0x10, 3, i4(*coords)) + rec(0x11, 0))
    leaf += child_rect(0, 2500, 1600, 2900, 68)
    leaf += text(child_dx + 700, child_dy + 2700, "RN1-m1_0_40")
    # This wire overlaps the first child wire, exercising a hierarchical merge.
    parent = boundary(dx - 800, dy, dx + 400, dy + 400)
    parent += text(dx - 400, dy + 200, "IN")
    parent += boundary(dx, dy + 3400, dx + 30000, dy + 3800)
    for x, name in ((200, "LEFT"), (29800, "RIGHT")):
        parent += text(dx + x, dy + 3600, name)
    parent += sref("leaf", dx - child_dx, dy - child_dy)
    return library([structure("leaf", leaf), structure("parent", parent)])


def electrical(path, aliases=None):
    # Element numbers and emission order aren't node identities.  Keep every
    # endpoint, value, multiplicity, subcircuit definition and interface.
    cards = Counter()
    scope = ""
    for line in path.read_text().splitlines():
        words = line.partition(";")[0].split()
        if not words or words[0].startswith("*"):
            continue
        if aliases:
            for i, word in enumerate(words[1:], 1):
                path_prefix, slash, local = word.rpartition("/")
                base, dot, suffix = local.partition(".")
                words[i] = path_prefix + slash + aliases.get(base, base) + dot + suffix
        kind = words[0].upper()
        if kind == ".SUBCKT":
            scope = words[1]
            cards[(scope, *words)] += 1
        elif kind == ".ENDS":
            scope = ""
        elif kind[0] in "RC":
            a, b = sorted(words[1:3])
            cards[(scope, kind[0], a, b, *words[3:])] += 1
        else:
            cards[(scope, kind[0], *words[1:])] += 1
    return cards


def extract(tag, relative, dx=0, dy=0, cx=0, cy=0, edit=False):
    dest = work / tag
    dest.mkdir(exist_ok=True)
    (dest / "layout.gds").write_bytes(layout(dx, dy, cx, cy, edit))
    command = shlex.split(magic) + ["-dnull", "-noconsole", "-rcfile", rc,
                                    str(HERE / "layout.tcl")]
    if os.environ.get("VALGRIND"):
        command = ["valgrind", "--trace-children=yes",
                   "--log-file=" + str(work / ("valgrind." + tag + ".%p.log"))] + command
    with (dest / "magic.log").open("w") as log:
        subprocess.run(command, cwd=dest, stdout=log,
                       stderr=subprocess.STDOUT, check=True, timeout=90,
                       env=dict(os.environ, RELATIVE=str(int(relative)),
                                CHECK_CACHE=str(int(tag == "relative"))))
    log = (dest / "magic.log").read_text()
    assert "COMPLETE" in log.splitlines(), tag
    if tag == "relative":
        assert log.count("Node naming modes differ in leaf.ext and leaf.res.ext") == 2, tag
    anchors = {}
    for line in log.splitlines():
        if not line.startswith("ANCHOR "):
            continue
        _, name, layer, x, y, _, _, physical_x, physical_y = line.split()
        assert layer in ("metal1", "metal2", "m1", "m2"), line
        assert (x, y) == (physical_x, physical_y), line
        anchors[name] = (int(x), int(y))
    assert len(anchors) == 4 and any(n.endswith("r#") for n in anchors), (tag, anchors)
    assert "HIER_LOOKUP_OK" in log.splitlines(), tag
    cards = {p.stem: electrical(p) for p in dest.glob("*.spice")}
    assert set(cards) == {"off-off", "on-off", "off-on", "on-on"}, tag
    for deck in cards.values():
        assert any(k[1] == "C" for k in deck), tag
        assert any("RN1-m1_0_40" in item for k in deck for item in k), tag
    assert any(k[1] == "R" and float(k[-1]) > 0 for k in cards["off-on"]), tag
    return anchors, cards


original, original_cards = extract("default", False)
legacy_shift, _ = extract("default-shift", False, 10000, -7000, -1200, 3200)
assert set(original) != set(legacy_shift), "legacy control did not move"
stable, reference = extract("relative", True)
assert sorted(stable.values()) == sorted(original.values())
assert all(n.startswith("rn2-") for n in stable), stable

# Prove that turning the mode on only relabels the extracted graph, using
# physical coordinates to match the two extractions of the very same GDS.
def by_location(variant, cell):
    nodes = {}
    for line in (work / variant / (cell + ".ext")).read_text().splitlines():
        row = shlex.split(line)
        if row and row[0] in ("node", "substrate") and row[1].endswith("#"):
            nodes[tuple(row[4:7])] = row[1]
    return nodes

aliases = {}
for cell in ("leaf", "parent"):
    absolute = by_location("default", cell)
    relative = by_location("relative", cell)
    assert absolute.keys() == relative.keys(), cell
    for anchor, name in relative.items():
        aliases[name] = absolute[anchor]
        aliases[name[:-1]] = absolute[anchor][:-1]
for deck in original_cards:
    assert electrical(work / "relative" / (deck + ".spice"), aliases) == original_cards[deck], deck
for tag, dx, dy, cx, cy in (("repeat", 0, 0, 0, 0),
                             ("small", 10, 10, 10, 10),
                             ("large", 10000, -7000, -1200, 3200)):
    anchors, cards = extract(tag, True, dx, dy, cx, cy)
    assert set(anchors) == set(stable), tag
    for name, (x, y) in stable.items():
        assert anchors[name] == (x + cx // 5, y + cy // 5), (tag, name)
    assert cards == reference, tag
_, edited = extract("edit", True, edit=True)
assert edited["off-off"] != reference["off-off"], "shortening metal did not change capacitance"
print("Stable names, physical lookup, hierarchy and distributed-RC connectivity passed.")
