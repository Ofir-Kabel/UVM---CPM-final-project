class SmartInjectionCallback extends uvm_callback;
  `uvm_object_utils(SmartInjectionCallback)
  
  //Register Model handle
  RegBlock reg_model;

  //payload corruption control
  bit enable_payload_corner = 0; 
  int payload_corner_rate   = 20;

  //drop injection control
  bit enable_drop_injection     = 0;
  int drop_injection_rate       = 10; 
  rand bit [3:0] target_drop_opcode  = 4'hA; 

  constraint drop_op_c {target_drop_opcode == 4'hA;}


  function new(string name = "SmartInjectionCallback");
    super.new(name);
  endfunction


  virtual task pre_drive(InputDriver drv, MyStreamTxn txn);
    if (enable_payload_corner) begin
      if ($urandom_range(1, 100) <= payload_corner_rate) begin
        `uvm_info("CB_INJECT", $sformatf("Injecting CORNER CASE Payload: 0xFFFF (Old: %0h)", txn.in_payload), UVM_MEDIUM)
        txn.in_payload = 16'hFFFF;
      end
    end

    if (enable_drop_injection) begin
         if ($urandom_range(1, 100) <= drop_injection_rate) begin
            `uvm_info("CB_INJECT", $sformatf("Injecting DROP Opcode: %0h (Old: %0h)", target_drop_opcode, txn.in_opcode), UVM_MEDIUM)
            txn.in_opcode =  reg_model.drop_cfg_reg.DROP_OPCODE.get_mirrored_value();
      end
    end

  endtask
endclass