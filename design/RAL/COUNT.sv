`include "top_defs.svh"

class COUNT extends uvm_reg;
  `uvm_object_utils(COUNT)

  uvm_reg_field VAL;

  function new(string name = "COUNT");
    super.new(name, REG_DATA_WIDTH, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    VAL = uvm_reg_field::type_id::create("VAL");

    VAL.configure(
        .parent(this),
        .size(32),          // Full 32-bit width
        .lsb_pos(0),
        .access("RO"),
        .volatile(1),       // HW updates this
        .reset(32'd0),
        .has_reset(1),
        .is_rand(0),
        .individually_accessible(0)
    );
  endfunction
endclass