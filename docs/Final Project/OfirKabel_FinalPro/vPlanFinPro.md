---
marp: true
theme: default
paginate: true
header: "CPM Verification Plan"
footer: "VPlan | Rev 1.0"
style: |
  section {
    font-size: 22px;
  }
  table {
    font-size: 18px;
    width: 100%;
  }
  th {
    background-color: #f0f0f0;
  }
---

# Verification Plan (VPlan)
## Configurable Packet Modifier (CPM)
### Project Overview, Strategy, and Execution

---

# 1. Project Overview & Scope

**DUT Summary**
The **Configurable Packet Modifier (CPM)** is a hardware block processing single-beat packets on a streaming interface.
* **Function:** Deterministic transformations (PASS, XOR, ADD, ROT) or packet drops based on configuration.
* **Interfaces:** Streaming Input, Streaming Output (Ready/Valid), and Register Control Interface.
* **Registers:** `CTRL`, `MODE`, `PARAMS`, `DROP_CFG`, `STATUS`, and `Counters`.

**Verification Objectives**
* **Functional Accuracy:** Verify all 4 processing modes and drop logic.
* **Timing Correctness:** Verify deterministic latency (0-2 cycles) and backpressure handling.
* **UVM Compliance:** Implement strict separation of Control Model (Test/VSeq) and Data Path.

---

# 1.1 Scope Definitions

| **In Scope** | **Out of Scope** |
| :--- | :--- |
| Single-beat packet processing (ID, Opcode, Payload). | Multi-beat packets / Packet framing. |
| Configuration via RAL (Registers). | Packet reordering (Design guarantees strict order). |
| Deterministic Pipeline Latency (0-2 cycles). | Verification of the Control/Register bus protocol itself. |
| Flow control (Ready/Valid) & Backpressure. | Interrupt generation, DMA, or Memory interfaces. |
| Packet Drop logic & Counter integrity. | Asynchronous reset behavior (Reset is synchronous). |

---

# 2. Verification Strategy & Architecture

**Methodology**
* **UVM Architecture:** Top-level `MyTest` controls `MyVirtualSequence`, which orchestrates Agents and RAL.
* **No Direct Access:** Tests must not access DUT signals directly, all config via `uvm_config_db` or RAL.

**Stimulus Generation**
* **Constrained-Random:** `base_traffic_seq` for random IDs, Opcodes, and Payloads.
* **Scenario-Based:** `stress_seq` (Burst traffic/Backpressure), `drop_seq` (Forced drops).
* **Factory Override:** Could use a OutputDriverStress but I found it more easy to control from the test on his operation using knobs.

---

# 2.1 Checking Mechanisms

**Self-Checking Scoreboard**
* **Data Flow:** Compares transactions from `MyInputMonitor` (via RefModel) and `MyOutputMonitor` in `MyScoreboard`.
* **Invariant Check:** Ensures `COUNT_IN == COUNT_OUT + DROPPED_COUNT` at end-of-test.

**Reference Model (`MyRefModel`)**
* Models the datapath logic (XOR/ADD/ROT) based on `MODE` sampled at `in_fire` time.
* Predicts expected output payload and latency, or filters dropped packets.

**Protocol Checking (SVA)**
* **Input Stability:** `in_valid && !in_ready` $\to$ input fields stable.
* **Output Stability:** `out_valid && !out_ready` $\to$ output fields stable.
* **Bounded Liveness:** Output must appear within defined bound after acceptance.

---

# 3. Requirements Traceability Matrix (RTM)

| ID | Requirement | Method | Artifact / Checker |
| :--- | :--- | :--- | :--- |
| **R1** | **Processing Modes:** Correct calc for PASS, XOR, ADD, ROT. | Scoreboard | `RefModel` Transformation Logic. |
| **R2** | **Latency:** Output appears after 0, 1, or 2 cycles. | SVA | `Bounded Liveness Assertion`. |
| **R3** | **Drop Logic:** Drop if `DROP_EN=1` & Opcode match. | RefModel | `RefModel` Drop Logic + `DROPPED_COUNT` check. |
| **R4** | **Ordering:** Strict in-order processing. | Scoreboard | FIFO Queue Comparison. |
| **R5** | **Backpressure:** Data stability during stall. | SVA | `input_stability`, `output_stability`. |
| **R6** | **Counter Invariant:** `IN = OUT + DROP`. | Scoreboard | `check_phase()` invariant check. |

---

# 4. Functional Coverage Plan

**Target Goal:** 100% on Priority Bins.

| Coverage Item | Description | Target / Source Bins |
| :--- | :--- | :--- |
| **Mode** (`mode_cp`) | Cover all 4 modes (PASS, XOR, ADD, ROT). | **100%** (Mandatory). |
| **Opcode** (`opcode_cp`) | Cover range of opcodes [0:15]. | **90%**. |
| **Cross Coverage** | `MODE` $\times$ `OPCODE`. | **80%**. |
| **Drop Event** | Specific bin for when a drop occurs. | Hit at least once. |
| **Stall Event** | Bin for Backpressure (Ready=0 while Valid=1). | Hit at least once. |

---

# 5. Test Plan and Stimulus Execution

| Test Name | Type | Purpose | Sequence / Action |
| :--- | :--- | :--- | :--- |
| **ral_reset** | RAL | Verify register reset values. | `uvm_reg_hw_reset_seq`. |
| **TestBase** | Random | Basic connectivity, few packet per mode. | `base_traffic_seq` (simple). |
| **TestStress** | Random | High throughput, backpressure injection. | `stress_traffic_seq`. |
| **TestDrop** | Random | Validate the dropping opreration | `drop_traffic_seq` |

---

# 6. Closure & Metrics

**Exit Criteria (Definition of "Done")**
1.  **Test Pass Rate:** 100% (No runtime hangs/fatal errors).
2.  **Scoreboard:** 0 Mismatches reported.
3.  **Assertions:** All SVA passed (Stability & Liveness).
4.  **Coverage:** Targets met (Mode 100%, Opcode >90%, Cross >80%).
5.  **RAL:** Reset sequence passes cleanly.
6.  **Code Structure:** Proper use of UVM Packages.

**Reflection on Randomization**
Using `randomize()` on the transaction fields combined with random `delay` insertion in the Driver/Monitor ensures we cover the "Stall" and "Cross" coverage buckets effectively, verifying the DUT's robustness under realistic bus conditions.

---


