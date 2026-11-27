# AXIOM-1
### Verified adaptive inference · SKY130HD · RTL to GDSII

[![RTL and snapshot checks](https://github.com/Josemedinan/axiom-1-asic/actions/workflows/check.yml/badge.svg)](https://github.com/Josemedinan/axiom-1-asic/actions/workflows/check.yml)

A compact inference macro that uses reduced activation precision when it can prove the classification decision is unchanged, and completes the exact computation when it cannot. The design reuses two arithmetic lanes and a single accumulator for both paths.

**240 × 240 µm · 20 MHz · 1.8 V · Nine extracted timing conditions**

![Final GDSII — KLayout](assets/klayout_full.png)

*Actual final GDSII rendered in KLayout. Integration-ready under the declared contract; chip-level fabrication acceptance remains pending. No silicon measurements are claimed.*

## Physical design

| Placed-cell detail | Metal routing |
|---|---|
| ![Placed standard cells in KLayout](assets/klayout_detail.png) | ![Metal routing in KLayout](assets/klayout_routing.png) |

<details>
<summary>Macro footprint and upper-metal power grid</summary>

![Power grid in KLayout](assets/klayout_power_grid.png)

</details>

Native KLayout canvas exports from the delivered geometry, with selected layers and a custom palette. [Image provenance](results/image_provenance.json).

## Implementation results

| Parameter | Result |
|---|---:|
| Process / library | SKY130A / sky130_fd_sc_hd |
| Macro footprint | 240 × 240 µm |
| Supply / clock | 1.8 V nominal / 50 ns |
| Features / accumulator | 8 × signed INT8 / 16-bit |
| Certified / fallback computation | 4 / 8 cycles |
| Minimum interval between requests | 6 / 10 cycles |
| Extracted timing | 9 RC/PVT combinations pass at the declared operating point |
| Layout checks | Magic/KLayout DRC, LVS, antenna and GDS XOR pass |
| Additional floating-metal check | Zero markers |

### Paired physical comparison

| Same-flow, same-width comparison | Adaptive macro | Exact two-MAC reference |
|---|---:|---:|
| Estimated energy per operation | 241.167 pJ | 277.225 pJ |
| Cell area, excluding filler/decap | 16,853.7 µm² | 21,728.3 µm² |
| 256-operation batch | 77,600 ns | 76,800 ns |
| Die footprint | 57,600 µm² | 57,600 µm² |

**13.01% lower estimated energy and 22.43% lower cell area**, with a **1.04% slower batch**, for one paired physical condition and 256 shared vectors. Both designs use 16-bit accumulators and the same constraints. Cell-area savings do not reduce the delivered die footprint.

![Research comparison](assets/research_results.png)

Energy is estimated from activity-annotated gate simulation, Liberty and extracted SPEF. Forced fallback increases the candidate estimate to **415.202 pJ/op**; the advantage is workload-dependent. These results establish a measured implementation tradeoff, not universal superiority.

## Architecture

```mermaid
flowchart LR
    IN[Input features] --> HIGH[High-digit products]
    HIGH --> ACC[Shared accumulator]
    ACC --> CHECK[Interval certificate]
    CHECK -->|Certified| OUT[Decision]
    CHECK -->|Uncertain| LOW[Exact residual]
    LOW --> ACC
    ACC -->|Residual complete| OUT
```

For `x = 16h + l`, the first pass computes `H = b + 16Σhw`. The exact score lies in `[H−1695, H+600]`. A decision is certified only when this entire interval lies on one side of zero; otherwise, the same lanes add `Σlw`.

The fixed reference uses weights `[-112,16,11,7,-1,1,0,5]`, bias `−2131`, and maps score0 to class1. Weights remain INT8. The activation digit has a four-bit payload plus sign/mode.

[Datapath and controller](rtl/axiom_shared16.sv) · [Independent-reference testbench](tests/tb.sv)

## Verification

- Numerical compositional induction over ten controller/index cases, supported by protocol and accepted-input PDR, bitvector identities and integer bounds.
- Ten nonvacuity controls and four rejected semantic mutations; proof replayed in a fresh workspace.
- RTL–netlist equivalence and PG-connected SDF simulation.
- 31 integration cases covering score ties, certificate boundaries, backpressure and reset cancellation.
- Nine extracted timing conditions and local physical checks; concise [verification scope](docs/verification.md) and [formal summary](results/formal_summary.json).

```sh
make test
make check
```

The public checks require Icarus Verilog and Ruby. CI runs the independent-reference RTL smoke test and artifact-integrity checks; it does not rerun physical signoff or the complete formal proof.

## Design files

| Location | Contents |
|---|---|
| [rtl/](rtl/) | Implemented datapath and controller |
| [tests/](tests/) | Executable reference checks |
| [physical/](physical/) | Final GDSII and LEF |
| [results/](results/) | Curated metrics and verification summaries |
| [docs/](docs/) | Verification and integration scope |

## Integration status

**TAPEOUT_READY=NO.** The macro passes the declared 0.75 ns transition contract at 50 ns; the stricter experimental 0.45 ns target retains eight violations. Full-chip routing, clock/IO/PG integration, density, pads/test requirements and manufacturer review remain pending.

Static IR/DC screening covers explicit ideal source contacts and two TT activity profiles. Transient, RMS/peak, package, temperature and lifetime signoff are not closed. The timing abstracts have a limited characterization context; receiver-chip review must use the actual environment.

A certificate guarantees agreement with the specified integer model under the formal assumptions. It does not establish clinical validity or protection against arbitrary physical faults. Certified inference and digit reuse have prior art; no novelty or patentability is claimed.

[Readiness](results/readiness.json) · [Physical summary](results/physical_summary.json) · [GDSII](physical/axiom_shared16.gds) · [LEF](physical/axiom_shared16.lef) · [Third-party provenance](THIRD_PARTY_NOTICES.md)
