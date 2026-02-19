
class SeqCfg extends uvm_sequence;
  `uvm_object_utils(SeqCfg)

  RegBlock        reg_model;
  randc bit [ 1:0] rand_mode;
  rand bit [15:0] rand_mask_val;
  rand bit [15:0] rand_cons_val;
  rand bit [ 3:0] rand_drop_opcode;
  rand bit        rand_drop_en;

  constraint params_c {
    rand_mask_val == 16'hFFFF;  // Fixed mask for better coverage analysis
    rand_cons_val == 16'h0001;  // Fixed constant for better coverage analysis
  }

  task body();

    //REG RESET
    uvm_reg_hw_reset_seq rst_seq = uvm_reg_hw_reset_seq::type_id::create("rst_seq");
    rst_seq.model = reg_model;
    rst_seq.start(null);  // Starts on the default sequencer mapped to RAL

    `uvm_info("VSEQ", "Reset phase done", UVM_LOW)

    //REG CONFIGURATION
    begin
      uvm_status_e status;  //returning the status of the reg OK,NOT_OK 
      reg_model.mode_reg.write(status, {30'b0, rand_mode});
      reg_model.params_reg.write(status, {rand_cons_val, rand_mask_val});  // Constant Params
      reg_model.drop_cfg_reg.write(status, {24'b0, rand_drop_opcode, 3'b0, rand_drop_en});
      reg_model.ctrl_reg.write(status, 32'h1);  // Start Processing
    end
  endtask

  task configure_drop_mode();
    uvm_status_e status;

    // Drop Enable = 1 (bit 0)
    // Drop Opcode = 0xA (bits 7:4) 
    reg_model.drop_cfg_reg.DROP_EN.set(1);
    reg_model.drop_cfg_reg.DROP_OPCODE.set(4'hA);
    reg_model.drop_cfg_reg.update(status);
  endtask

  task automatic mode_randomization();
    uvm_status_e status;
    forever begin

      if (this.randomize()) begin
        `uvm_info("SEQ_CFG", $sformatf("Randomized Switch: Mode=%0h, Param=%0h, Mask=%0h",
                                       rand_mode, rand_cons_val, rand_mask_val), UVM_LOW)
      end else begin
        `uvm_error("SEQ_CFG", "Randomization failed for MODE Sequence")
      end

      // if (reg_model == null) `uvm_fatal("SEQ_CFG", "reg_model is NULL!")
      // reg_model.mode_reg.write(status, {30'b0, rand_mode});
      // reg_model.params_reg.write(status, {rand_cons_val, rand_mask_val});

      if (reg_model == null) `uvm_fatal("SEQ_CFG", "reg_model is NULL!")
      reg_model.mode_reg.set(status, {30'b0, rand_mode});
      reg_model.params_reg.set(status, {rand_cons_val, rand_mask_val});

      reg_model.mode_reg.update(status);
      reg_model.params_reg.update(status);

      #100;
    end
  endtask  //automatic
endclass
