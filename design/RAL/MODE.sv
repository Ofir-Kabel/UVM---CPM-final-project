`include "top_defs.svh"

class MODE extends uvm_reg;
  `uvm_object_utils(MODE)

  rand uvm_reg_field MODE_VAL; // Renamed to avoid collision with class name

  // Constructor
  function new(string name = "MODE");
    super.new(name, REG_DATA_WIDTH, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    MODE_VAL = uvm_reg_field::type_id::create("MODE_VAL");

    MODE_VAL.configure(
        .parent(this),
        .size(2),           // Bits [1:0]
        .lsb_pos(0),
        .access("RW"),      // Read/Write
        .volatile(0),
        .reset(2'b00),      // Reset value 0
        .has_reset(1),
        .is_rand(1),
        .individually_accessible(0)
    );
  endfunction
endclass