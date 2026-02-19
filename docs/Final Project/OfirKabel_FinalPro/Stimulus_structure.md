```mermaid
graph TD
    %% --- Top Level ---
    TB_TOP(tb_top) 
    TB_TOP -->|"+UVM_TESTNAME"| DECISION{Which Test?}

    %% --- TestBase Path (Standard) ---
    DECISION -->|TestBase| BASE_PHASE[Build Phase]
    
    subgraph BASE [TestBase Scenario]
        direction TB
        BASE_PHASE --> B_SEQ[<b>SeqIn</b><br/>Standard Class<br/>Delay: 1-10 cycles]
        BASE_PHASE --> B_DRV[<b>OutputDriver</b><br/>Standard Class<br/>Normal Handshake]
        BASE_PHASE --> B_CB[<b>Callback</b><br/>Status: <b>DISABLED</b><br/>No Errors Injected]
        
        B_VSEQ(<b>SeqVirtual</b><br/>Run Phase<br/>Loops: ~3-5) -.-> B_SEQ
    end

    %% --- TestStress Path (Aggressive) ---
    DECISION -->|TestStress| STRESS_PHASE[Build Phase]

    subgraph STRESS [TestStress Scenario]
        direction TB
        STRESS_PHASE --> S_SEQ[<b>SeqInStress</b><br/>Derived Class<br/>Delay: 0 <br/>High Throughput]
        STRESS_PHASE -->|Factory Override| S_DRV[<b>OutputDriverStress</b><br/>Derived Class<br/>Creates Backpressure]
        STRESS_PHASE -->S_CB[<b>Callback</b><br/>Status: <b>DISABLED</b><br/>Injects Corrupt/Drop]
        
        S_VSEQ(<b>SeqVirtual</b><br/>Run Phase<br/>Loops: 50+) -.-> S_SEQ
    end

    %% --- TestDrop Path (Packets Dropping) ---
    DECISION -->|TestdDrop| DROP_PHASE[Build Phase]

        subgraph DROP [TestStress Scenario]
        direction TB
        DROP_PHASE -->D_SEQ[<b>SeqIn</b><br/>Derived Class<br/>Delay: 1-10 cycles <br/>High Throughput]
        DROP_PHASE --> D_DRV[<b>OutputDriver</b><br/>Derived Class<br/>Creates Backpressure]
        DROP_PHASE -->|Config| D_CB[<b>Callback</b><br/>Status: <b>ENABLED</b><br/>Injects Corrupt/Drop]
        
        D_VSEQ(<b>SeqVirtual</b><br/>Run Phase<br/>Loops: ~3-5) -.-> D_SEQ
    end

    %% --- Output ---
    B_DRV --> DUT
    S_DRV --> DUT
    D_DRV --> DUT

    %% --- Styling ---
    classDef base fill:#e1f5fe,stroke:#01579b,stroke-width:2px;
    classDef stress fill:#ffebee,stroke:#b71c1c,stroke-width:2px;
    classDef top fill:#fff3e0,stroke:#e65100,stroke-width:2px;
    
    class BASE,B_SEQ,B_DRV,B_CB,B_VSEQ base;
    class STRESS,S_SEQ,S_DRV,S_CB,S_VSEQ stress;
    class TB_TOP,DECISION top;
```