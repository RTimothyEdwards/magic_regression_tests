"""Small SKY130 structures with the same resistor split in different ways."""
import gzip
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'common'))
from gdslib import aref, boundary, library, sref, structure, text

# A 0.69 x 10 um high-sheet-resistance poly resistor, with local
# interconnect on the two terminals. All coordinates are in nm.
mask = boundary(-200, -290, 14360, 980, 79)
body = (boundary(0, 0, 14160, 690, 66) +
        boundary(2080, 0, 12080, 690, 66, 13) +
        boundary(-110, -110, 14270, 800, 94) +
        boundary(-95, -95, 14255, 785, 95))
for x, name in [(0, 'P'), (12000, 'N')]:
    body += (boundary(x+80, 250, x+2080, 440, 66, 44) +
             boundary(x, 0, x+2160, 690, 67) +
             text(x+1080, 345, name, 67, 5))


def pair(name):
    # Two rows rotated and mirrored. In parent coordinates the step
    # between rows is +4 um along X.
    return aref(name, 1, 2, [(2000, 500), (2000, 16500), (10000, 500)],
                angle=90, reflect=True)


# Put the gate in one cell and the channel implant and diffusion in
# another. The read style must see both when identifying the transistor.
gate = boundary(900, -250, 1100, 1250, 66)
active = (boundary(0, 0, 2000, 1000, 65) +
          boundary(-125, -125, 2125, 1125, 94) +
          boundary(-500, -500, 4000, 1500, 64) +
          boundary(3000, 200, 3500, 800, 65, 44) +
          boundary(2875, 75, 3625, 925, 93, 44) +
          boundary(3165, 415, 3335, 585, 66, 44) +
          boundary(3000, 200, 3500, 800, 67))

cells = [
    structure('gate', gate),
    structure('pmos', active + sref('gate', 0, 0)),
    structure('pmos_flat', active + gate),
    structure('implant', mask),
    structure('body', body),
    structure('wrapper', sref('implant', 0, 0)),
    structure('wire', boundary(0, 0, 2000, 400)),
    structure('flat', mask + body),
    structure('below', body + sref('wrapper', 0, 0) + sref('wire', 0, 200000)),
    structure('above', mask + sref('body', 0, 0)),
    # The same body also occurs under a different implant in a second root.
    structure('high', boundary(-200, -290, 14360, 980, 86) + sref('body', 0, 0)),
    structure('siblings', pair('body') + pair('implant')),
]
with open('bottom.gds', 'wb') as f:
    f.write(library(cells))
with gzip.open('top.gds.gz', 'wb') as f:
    f.write(library(reversed(cells)))
with open('reset.gds', 'wb') as f:
    f.write(library([structure('keep', mask + body),
                     structure('reset', sref('keep', 0, 0))]))
