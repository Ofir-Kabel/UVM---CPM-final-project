# Configurable Packet Modifier (CPM) Verification Environment

## Overview
This project implements a SystemVerilog-based verification environment for the Configurable Packet Modifier (CPM) IP (DUT: `cpm_rtl_v1.sv`). The CPM processes single-beat packets with transformations (PASS, XOR, ADD, ROT) or drops, configurable via registers. The verification uses UVM methodology including transactions, drivers, monitors, reference model, scoreboard, coverage collector, and sequencers for directed/random tests.

**Key Features**:
- Streaming interfaces with ready/valid handshakes and SVAs for protocol checking.
- Reference model for golden packet transformations.
- Functional coverage for modes, opcodes, payloads, and crosses.
- Python scripts for include cleaning, result analysis, and simulation automation.
- QuestaSim/ModelSim scripts for compilation, elaboration, and simulation.

**Design Rationale**:
- **Modular and Reusable**: Components are classes with clear interfaces, enabling extension (e.g., stress drivers).
- **Coverage-Driven**: Randomization with constraints targets corners; coverage guides iterations.
- **Self-Checking**: Scoreboard compares ref vs. actual; invariants check counters.
- **Automation**: Python scripts handle flows, reducing manual errors.

**DUT Behaviors Verified**:
- Packet transformations with deterministic latencies.
- Drop based on opcode/enable.
- Backpressure handling (depth-2 buffer).
- Register configs/resets.
- Invariants (IN = OUT + DROPPED).

![VPlan](docs/Final%20Project/OfirKabel_FinalPro/Vplan_flow_diagram.png)

## UVM Components
- **Transactions**: `MyStreamTxn.sv` (packets), `MyRegTxn.sv` (reg bus).
- **Agents**: Input/Output for streams; Reg for bus.
- **Drivers/Monitors**: Handle handshakes; monitors broadcast to ref/scoreboard/subscriber.
- **Reference Model**: `RefModel.sv` - Applies modes/drops using RAL mirrors.
- **Scoreboard**: `MyScoreboard.sv` - Queues expecteds, compares actuals, checks invariants.
- **Coverage**: `Subscriber.sv` - Collects opcode x mode, stalls.
- **Sequences**: `SeqVirtual.sv` orchestrates; derivatives for stress/drop.
- **RAL**: `ral_pkg.sv` - Models registers; adapter/predictor for bus integration.
- **Callbacks**: `SmartInjectionCallback.sv` - Injects faults.
- **Tests**: Base (nominal), Stress (backpressure), Drop (faults).

![UVM structure](docs/Final%20Project/OfirKabel_FinalPro/Fixing_FinProModel.png)

## Verification Plan (VPlan) Summary
- **Scope**: Functional verification of modes, drops, latencies, ordering.
- **Metrics**: 100% mode coverage, >90% opcode, >80% crosses; 0 mismatches.
- **Tests**:
  - Nominal: Random modes/packets.
  - Stress: Zero delays, backpressure.
  - Drop: Enable drops, inject matching opcodes.
- **Closure**: Pass rate 100%; coverage targets met; no SVA fails.

## Python Scripts
- **top_defs_include.py**: Cleans redundant includes in SV files.
- **analyze_results.py**: Parses logs for passes/mismatches/errors/SVAs; generates summary_report.txt.

## Simulation Flow
1. **Dependency Sorting**: Run `python scripts/top_defs_include.py` (cleans includes).
2. **Compilation**: `vlog` all SV files (use +incdir for paths).
3. **Simulation**: `vsim tb_top +UVM_TESTNAME=TestBase` (add +coverage).
4. **Coverage**: Generate `coverage_report.txt` via `vcover`.
5. **Analysis**: Parse log via `analyze_results.py` → `summary_report.txt`.

**Full Flow**: Adapt `run.py` from similar projects; run all steps.

## Getting Started
1. Install QuestaSim/ModelSim and Python 3.
2. Clean includes: `python scripts/top_defs_include.py`.
3. Compile/simulate: Use vsim with +UVM_TESTNAME.
4. View coverage: `coverage_report.txt`.
5. Extend: Add tests in `TestBase.sv`; update VPlan.

## Known Limitations
- Assumes clean RTL; no formal verification.
- Randomization constraints tunable for more corners.
- Clock fixed at 10ns; adjust in `tb_top.sv`.

For questions, contact Oykabel@gmail.com.
