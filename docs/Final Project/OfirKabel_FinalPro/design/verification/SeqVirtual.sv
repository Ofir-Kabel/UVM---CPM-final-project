class SeqVirtual extends uvm_sequence;

  `uvm_object_utils(SeqVirtual)

  // 1. MUST UNCOMMENT THESE TO WORK
  RegBlock                            reg_model;  // Handle to RAL model (Must be set by Test)
  rand bit                     [ 1:0] rand_mode;
  rand bit                     [15:0] rand_cons_val;
  rand bit                     [ 3:0] rand_drop_opcode;
  rand bit                            rand_drop_en;
  rand int                            rand_packets;
  rand int                            rand_loop;
  rand bit stress_enable;

  // Handles to the sub-sequencers
  uvm_sequencer #(MyStreamTxn)        in_pac_sequncer;
  uvm_sequencer #(MyStreamTxn)        out_pac_sequncer;

  // Constraint: default to a reasonable number
  constraint loop_c {soft rand_loop == 5;}
  constraint pkt_c {soft rand_packets == 10;}

//Constructor
  function new(string name = "SeqVirtual");
    super.new(name);
  endfunction

  virtual task body();

    // ============================================
    // SEQ - RESET & CONFIGURATION
    // ============================================
    begin
      SeqCfg seq_cfg = SeqCfg::type_id::create("seq_cfg");

      // CRITICAL FIX: Must pass the RegModel handle!
      seq_cfg.reg_model        = reg_model;

      // Copy random values from Virtual Seq to Config Seq
      seq_cfg.rand_mode        = rand_mode;
      seq_cfg.rand_cons_val    = rand_cons_val;
      seq_cfg.rand_drop_opcode = rand_drop_opcode;
      seq_cfg.rand_drop_en     = rand_drop_en;

      if (!seq_cfg.randomize()) begin
        `uvm_error("VSEQ", "Randomization failed for Config")
      end

      // Use .start(null) instead of .body() for proper UVM flow
      seq_cfg.start(null);
    end

    `uvm_info("VSEQ", "Configuration phase done", UVM_LOW)

    // ============================================
    // SEQ - TRAFFIC
    // ============================================

    begin
      SeqCfg seq_cfg = SeqCfg::type_id::create("seq_cfg");
      SeqIn seq_in = SeqIn::type_id::create("seq_in");
      SeqOut seq_out = SeqOut::type_id::create("seq_out");
      uvm_status_e status;

      seq_cfg.reg_model = reg_model;
      seq_out.reg_model = reg_model;
      seq_out.stress_enable = stress_enable;
      seq_in.stress_enable = stress_enable;

      //the seq_out is working in forever loop
      fork
        seq_out.start(out_pac_sequncer);
      join_none

      repeat (rand_loop) begin
        if (!seq_cfg.randomize() with {rand_mode == rand_mode;  rand_drop_en == rand_drop_en;})
          `uvm_error("VSEQ", "Rand Config Failed");
        seq_cfg.start(null);
        seq_cfg.reg_model.update(
            status); // Update mirror values after config sequence to ensure RefModel has the latest config

        //time to stable the configuration before starting the traffic
        #70;
        if (!seq_in.randomize() with {num_packets == rand_packets;})
          `uvm_error("VSEQ", "Rand Traffic Failed");
        seq_in.start(in_pac_sequncer);
      end

      // Wait for the traffic to finish
      #150;
      disable fork;

    end

    begin
      uvm_status_e status;
      int in_cnt;
      int out_cnt;
      int drop_cnt;

      //WE WANT TO UPDATE THE MIRROR VALUES BEFORE THE SCB GOES TO THE CHECK PHASE 
      //SO WE READ FROM THE COUNTERS REGISTER.
      reg_model.count_in_reg.read(status, in_cnt);
      reg_model.count_out_reg.read(status, out_cnt);
      reg_model.dropped_count_reg.read(status, drop_cnt);
    end

    #100ns;
    `uvm_info("VSEQ", "Traffic phase done", UVM_LOW)

  endtask
endclass
