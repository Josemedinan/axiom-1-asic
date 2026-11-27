# AXIOM-1
### SystemVerilog inference hardware · Formal guarantees · SKY130HD GDSII

[![RTL and snapshot checks](https://github.com/Josemedinan/axiom-1-asic/actions/workflows/check.yml/badge.svg)](https://github.com/Josemedinan/axiom-1-asic/actions/workflows/check.yml)

AXIOM-1 is a fixed-model inference macro that certifies a reduced-precision decision when an integer error interval excludes the classification threshold. Otherwise, the same arithmetic lanes complete the exact residual. This repository is **independent of PMUT-EDGE**.

**Status: macro prepared for integration under a declared contract. TAPEOUT_READY=NO.** Local physical checks pass; receiver-chip integration and fabrication acceptance remain pending. No fabricated device or clinical validity is claimed.

![AXIOM-1 actual GDS in KLayout](assets/klayout_full.png)

*Native KLayout image export from the final GDSII, with a custom layer palette. Geometry is unchanged; this is not an illustration or a fabricated-silicon photograph.*

## Inside the layout — KLayout

| Placed standard cells and interconnect detail | Metal routing |
|---|---|
| ![KLayout placed-cell detail](assets/klayout_detail.png) | ![KLayout metal routing](assets/klayout_routing.png) |

![KLayout macro footprint and upper-metal power grid](assets/klayout_power_grid.png)

*Macro footprint and upper-metal power grid, shown by selecting the actual GDS layers in KLayout. Views are native layout exports rather than reconstructed SVG diagrams. [Image provenance](results/image_provenance.json).*

## The SystemVerilog

The hardware is in **[rtl/axiom_shared16.sv](rtl/axiom_shared16.sv)**, with an **[independent-reference testbench](tests/tb.sv)**. Two arithmetic lanes share one accumulator between high-digit inference and exact low-digit completion. The RTL implements the certificate, fallback controller, ready/valid interface, reset and retained outputs.

```systemverilog
wire signed [12:0] p0 = digit0 * weight(index);
wire signed [12:0] p1 = digit1 * weight(index1);
wire signed [15:0] pair_sum = $signed(p0) + $signed(p1);
wire signed [15:0] next_acc = acc +
    (state == FAST ? pair_sum * 16'sd16 : pair_sum);
```

*Excerpt from the implemented datapath. The exact model and certificate conditions are documented below.*

## Results and limits

| Metric | Result |
|---|---|
| Technology | SKY130A / sky130_fd_sc_hd |
| Macro footprint | 240 × 240 µm |
| Nominal supply / clock | 1.8 V / 20 MHz, 50 ns |
| Interface | 8 signed INT8 features, ready/valid, one pending operation |
| Computation | 4 cycles certified; 8 cycles with residual fallback |
| Minimum acceptance interval | 6 / 10 cycles without stalls |
| Local layout checks | Magic/KLayout DRC, LVS, antenna and GDS XOR pass |
| Extracted timing | 9 RC/PVT combinations pass the declared 0.75 ns transition contract |
| Additional DRC | Floating-metal group enabled: zero markers |
| Formal | Numerical compositional induction, protocol/input-binding PDR, RTL–netlist equivalence |
| Integration tests | PG-connected SDF simulation; 31 boundary/hold/reset known-answer cases |

For **one paired physical condition and 256 shared test vectors**, shared16 uses **241.167 pJ/op estimated** versus 277.225 for exact two-MAC INT8: **13.01% less estimated energy and 22.43% less cell area**, with a **1.04% slower batch**. Both use 16-bit accumulators and the same die. This is not universal industrial superiority. The stricter experimental 0.45 ns transition target still has eight violations.

![Measured-flow research comparison](assets/research_results.png)

Energy uses activity-annotated gate simulation, Liberty and extracted SPEF, not silicon measurements. Forced fallback raises the candidate estimate to **415.202 pJ/op**. Static IR/DC screening is conditional on explicit ideal source contacts and two TT activity profiles; it does not close transient, RMS/peak, package or lifetime signoff.

## What the comparison shows

| Same-flow comparison | AXIOM shared16 | Exact two-MAC INT8 |
|---|---:|---:|
| Estimated energy / operation | 241.167 pJ | 277.225 pJ |
| Cell area, excluding filler/decap | 16,853.7 µm² | 21,728.3 µm² |
| Duration of the 256-operation batch | 77,600 ns | 76,800 ns |
| Physical die footprint | 57,600 µm² | 57,600 µm² |

The demonstrated tradeoff is less cell area and workload-dependent energy at slightly lower throughput. A smaller cell-area count does not mean that the delivered die footprint was reduced.

## Architecture

```mermaid
flowchart LR
 I[8 signed INT8 features] --> H[High-digit products with INT8 weights]
 H --> B[Shared 16-bit accumulator]
 B --> C[Interval decision certificate]
 C -->|sound margin| O[Class + certificate]
 C -->|uncertain or requested fallback| L[Low-digit residual on same lanes]
 L --> B
 B -->|exact completion| O
```

With `x=16h+l`, compute `H=b+16Σhw`. The exact score lies in `[H−1695,H+600]`. Certify class1 if the lower bound is nonnegative, class0 if the upper bound is negative; otherwise add `Σlw`. Weights are INT8, with a four-bit activation payload plus sign/mode—not a fully INT4 network.

The fixed reference is `b+Σxw>=0`, weights `[-112,16,11,7,-1,1,0,5]`, bias `−2131`. A certificate guarantees agreement with this integer reference under the formal assumptions, not agreement with clinical labels or immunity to physical faults.

Certified/adaptive inference and digit reuse have prior art. Optimal global confidence thresholds for the same approximation give the same coverage here; no novelty or patentability is claimed. Earlier 24-bit savings nearly disappear against the narrower exact baseline, so the reported comparison narrows **both** designs.

## Repository guide

| Directory | Contents |
|---|---|
| `rtl/` | Synthesizable fixed-model SystemVerilog |
| `physical/` | Actual GDSII and integration LEF |
| `constraints/` | The declared 0.75 ns / 50 ns SDC |
| `assets/` | GDS rendering, derived physical views and result chart |
| `results/` | Concise machine-readable evidence and limitations |
| `tests/` | Independent-reference RTL smoke test |
| `docs/` | Verification scope and integration requirements |

## Public checks

```sh
make test
make check
```

Requires Icarus Verilog and Ruby. No PDK is needed for these checks. They test the actual RTL against an independent integer reference and verify the curated snapshot. GitHub Actions runs the same checks; it does **not** rerun physical signoff or the full formal proof.

[Verification and handoff](docs/verification.md) · [Readiness](results/readiness.json) · [Physical summary](results/physical_summary.json) · [GDSII](physical/axiom_shared16.gds) · [LEF](physical/axiom_shared16.lef)

This curated repository excludes raw logs, waveforms, EDA caches, installed PDK/toolchains and multi-generation research history. Those remain local. Summaries retain negative results and limitations.
