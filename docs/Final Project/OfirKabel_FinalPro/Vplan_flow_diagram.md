```mermaid
sequenceDiagram
    autonumber
    participant Test
    participant VSEQ as Virtual Seq
    participant SEQ as Sequence
    participant RAL as RAL (Reg Model)
    participant ADP as Adapter
    participant DRV as Driver
    participant DUT as DUT (Hardware)
    participant MON as Monitor
    participant PRED as RAL Predictor
    participant RM as Ref Model
    participant SCB as Scoreboard

    Note over Test, DUT: 1. STIMULUS PATH (Active)

    Test->>VSEQ: start()
    VSEQ->>SEQ: start()
    
    rect rgb(240, 248, 255)
        note right of SEQ: Register Write Operation
        SEQ->>RAL: reg.write(value)
        activate RAL
        RAL->>ADP: reg2bus(rw_info)
        activate ADP
        ADP-->>RAL: return bus_item
        deactivate ADP
        
        RAL->>DRV: start_item(bus_item)
        activate DRV
        DRV->>DUT: Drive Pin Interface
        DRV-->>RAL: item_done() (Back-pressure release)
        deactivate DRV
        RAL-->>SEQ: write complete
        deactivate RAL
    end

    Note over DUT, SCB: 2. REACTIVE PATH (Monitoring & Prediction)

    DUT-->>MON: Signal Transition Detected
    activate MON
    MON->>MON: Assemble Transaction
    
    par Parallel Analysis Paths
        note right of MON: Path A: RAL Mirror Update
        MON->>PRED: write(bus_item)
        activate PRED
        PRED->>ADP: bus2reg(bus_item)
        activate ADP
        ADP-->>PRED: return reg_info
        deactivate ADP
        PRED->>RAL: predict() / Update Mirror
        deactivate PRED

        note right of MON: Path B: Reference Logic
        MON->>RM: write(trans)
        activate RM
        RM->>RAL: get_mirror_value() / get_desired()
        RM->>RM: Predict Next State
        RM->>SCB: write(expected_trans)
        deactivate RM

        note right of MON: Path C: Actual Verification
        MON->>SCB: write(actual_trans)
        activate SCB
        SCB->>SCB: compare(expected, actual)
        deactivate SCB
    end
    deactivate MON

    rect rgb(255, 240, 240)
        note right of SEQ: Register Read (Sampling)
        SEQ->>RAL: reg.read()
        activate RAL
        RAL->>DRV: Read Transaction
        DRV->>DUT: Read Pins
        DUT-->>DRV: Return Data
        DRV-->>RAL: Return Data
        RAL->>RAL: Update Value
        RAL-->>SEQ: return data
        deactivate RAL
        
        note right of SCB: Synchronization Point
        Note over MON, SCB: Monitor observes the Read response simultaneously.<br/>Scoreboard compares DUT Read Data vs RAL Mirror (if configured).
    end
```