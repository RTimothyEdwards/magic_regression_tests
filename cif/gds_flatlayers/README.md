# Device recognition across GDS cell boundaries

Related to [Magic issue 465](https://github.com/RTimothyEdwards/magic/issues/465).

The SKY130A input rules distinguish a precision poly resistor from ordinary
resistive poly using an implant. If the implant is in a separate cell, reading
each cell independently can give a clean DRC result and the wrong SPICE model.
The test asks the reader to combine input paint on the relevant branches
before applying the device rules.

The fixtures cover an implant below the body, above it, and in a sibling.
One body occurs under two different implants in separate library roots.
A mirrored, rotated array checks placement and local label names. A wire
cell with no selected input layer must stay instanced. A split pMOS and its
single-cell counterpart must produce the same device card, including size.
All roots must pass full DRC.

Run both child-first GDS and parent-first compressed GDS. The test checks
for the read option at runtime so it can also run on builds with a backport.
