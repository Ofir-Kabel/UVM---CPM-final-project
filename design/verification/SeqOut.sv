class SeqOut extends uvm_sequence #(MyStreamTxn);
  `uvm_object_utils(SeqOut)

  RegBlock reg_model;  // Handle to RAL model (Must be set by Test)
  bit [1:0] cfg_mode;
  rand bit stress_enable;
  rand int delay_cycles;

  // constraint delay_c{ delay_cycles ==0;}

  function new(string name = "SeqOut");
    super.new(name);
  endfunction

  //now we can control the randomization of the packet here if needed
  virtual task define_delay(MyStreamTxn req);
    if (reg_model == null) begin
      `uvm_fatal("SEQ_OUT",
                 "reg_model handle is NULL! Please set it in the virtual sequence before starting.")
    end

    if (stress_enable) begin
      req.delay_cycles = 0;
    end else begin
      cfg_mode = reg_model.mode_reg.MODE_VAL.get_mirrored_value();
      case (cfg_mode)
        PASS: delay_cycles = 0;
        XOR: delay_cycles = 1;
        ADD: delay_cycles = 2;
        ROT: delay_cycles = 1;
        default: `uvm_error("SEQ_OUT", "Undefined MODE undifiend delay")
      endcase
      req.delay_cycles = delay_cycles;
    end
  endtask

  virtual task body();
    MyStreamTxn req;
    forever begin
      req = MyStreamTxn::type_id::create("req");
      start_item(req);
      define_delay(req);
      finish_item(req);
    end
  endtask
endclass
