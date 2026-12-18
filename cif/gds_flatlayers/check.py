"""Check both physical results and names, without relying on instance order."""
from pathlib import Path

log = Path('magic.log').read_text().splitlines()


def devices(cell, count=1):
    assert 'COUNT ' + cell + ' 0' in log, (cell, 'full DRC failed')
    lines = Path(cell + '.spice').read_text().splitlines()
    cards = [s.split() for s in lines if s.startswith('X')]
    assert len(cards) == count, (cell, cards)
    return cards


assert 'CHILDREN below wire' in log, 'unrelated hierarchy lost'
for cell in ['flat', 'below', 'above', 'high', 'siblings']:
    model = 'high' if cell == 'high' else 'xhigh'
    terminals = set()
    for card in devices(cell, 2 if cell == 'siblings' else 1):
        assert card[4] == 'sky130_fd_pr__res_' + model + '_po_0p69', card
        assert 'l=10' in card, card
        pins = card[1:3]
        # Names on the root stay unqualified. Names copied from a child
        # remain distinct even when two array elements use the same cell.
        if cell in ('flat', 'below'):
            assert set(pins) == {'P', 'N'}, card
        else:
            assert {p.split('.')[-1] for p in pins} == {'P', 'N'}, card
        assert terminals.isdisjoint(pins), card
        terminals.update(pins)

# The same input operation should recognize a transistor across a cell
# boundary. Compare the complete card except for its instance identifier.
pmos = devices('pmos')[0]
assert 'sky130_fd_pr__pfet_01v8' in pmos, pmos
assert pmos[1:] == devices('pmos_flat')[0][1:], pmos
