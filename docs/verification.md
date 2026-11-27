# Verification and integration scope

Numerical correctness uses ten inductive FSM/index cases, protocol and accepted-input binding PDR, bitvector digit identity, integer bounds, ten nonvacuity checks and four rejected semantic mutations. The proof was replayed in a fresh temporary workspace. Earlier monolithic timeouts remain negative evidence; the accepted proof is compositional, not a renamed monolithic success. The public RTL smoke test is additional evidence, not that formal proof.

The GDS is the unchanged R3 macro geometry. Local DRC/LVS/antenna/XOR checks and nine extracted timing conditions passed under the original 0.75 ns contract, at 50 ns. An experimental 0.45 ns target retains eight transition violations. Full-chip metal density, receiver routing/clock/IO/PG stitching and manufacturer decks/review remain pending.

All interfaces are synchronous. Reset is synchronous active-low and must be sampled before use. Backpressure holds output. Fault is a synchronous fallback request up to the FAST decision, not a physical error detector. The reference tie score0 maps to class1. Weights are fixed by implementation, not programmable.

The example characterization uses 50% clock duty, 0.15 ns clock transition, 0.25 ns uncertainty, 10 ns IO delays and 0.0334 pF output loads. The input-delay contract includes a 10 ns minimum; a receiver with different arrivals must close its own hold/setup. This macro has no pads, ESD network, scan coverage or fabrication package.

MIT-BIH RR features came from annotated beat locations, not a raw-ECG/QRS detector. The small N/V demonstration and failed ReLU generalization do not establish clinical validity. Public energy figures are workload-conditioned model estimates; no silicon measurements are reported.

Direct antecedents include [CoMPAQt](https://ddana.net.technion.ac.il/files/2025/08/CoMPAQt.pdf), [Stripes](https://people.ece.ubc.ca/aamodt/publications/papers/stripes-final.pdf) and [Loom](https://arxiv.org/abs/1706.07853). No universal superiority, novelty or foundry approval is claimed.
