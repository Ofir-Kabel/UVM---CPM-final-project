class MyStreamTxn extends uvm_sequence_item;

  //Properties
  rand logic in_valid;
  rand logic in_ready;
  randc logic [ID_WIDTH-1:0] in_id;
  rand logic [OPCODE_WIDTH-1:0] in_opcode;
  rand logic [PAYLOUT_WIDTH-1:0] in_payload;

  //controling the delay cycles output
  int delay_cycles;
   //constraint payload_c {in_payload inside {[0:10]};}
  //  constraint opcode_c {in_opcode == 7;}

  //Factory - for clonning
  `uvm_object_utils_begin(MyStreamTxn)
      `uvm_field_int(in_valid, UVM_ALL_ON)
      `uvm_field_int(in_ready, UVM_ALL_ON)
      `uvm_field_int(in_id,    UVM_ALL_ON) 
      `uvm_field_int(in_opcode, UVM_ALL_ON)
      `uvm_field_int(in_payload, UVM_ALL_ON)
      `uvm_field_int(delay_cycles, UVM_ALL_ON)
  `uvm_object_utils_end


    // Constructor (Required for UVM objects)
  function new(string name = "MyStreamTxn");  
    super.new(name);
  endfunction

endclass
