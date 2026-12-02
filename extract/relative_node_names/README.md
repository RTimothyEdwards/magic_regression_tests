# Translation of anonymous extracted nodes

The test generates a two-level SKY130 GDS. A wire in the parent contacts an
unlabeled child wire. Other conductors include an isolated triangular metal
tile, a coupled plate, a wire with ports at both ends, and a user label that
occupies the first case-insensitive prefix for relative names.

The test translates the whole design and also moves the child geometry while
compensating the instance placement. It checks each anonymous name and its
physical anchor with `goto`. It compares the electrical elements and ports in
flat and hierarchical SPICE, with and without distributed resistance. At a
fixed placement a map derived from physical anchors must reproduce the default
electrical graph. A shorter plate must change the extracted capacitance.

It also toggles the naming option during incremental extraction and checks
that SPICE export rejects an old resistance file in either direction. Builds
that do not advertise the option skip the test.
