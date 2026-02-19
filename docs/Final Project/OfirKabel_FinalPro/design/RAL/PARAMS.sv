`include "top_defs.svh"

class PARAMS extends uvm_reg;
  `uvm_object_utils(PARAMS)

  rand uvm_reg_field MASK;
  rand uvm_reg_field ADD_CONST;

  // Constructor
  function new(string name = "PARAMS");
    super.new(name, REG_DATA_WIDTH, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    MASK = uvm_reg_field::type_id::create("MASK");
    ADD_CONST = uvm_reg_field::type_id::create("ADD_CONST");

    // Bits [15:0]
    MASK.configure(
        .parent(this),
        .size(16),
        .lsb_pos(0),
        .access("RW"),
        .volatile(0),
        .reset(16'h0000),
        .has_reset(1),
        .is_rand(1),
        .individually_accessible(0)
    );

    // Bits [31:16]
    ADD_CONST.configure(
        .parent(this),
        .size(16),
        .lsb_pos(16),           // Starts at bit 16
        .access("RW"),
        .volatile(0),
        .reset(16'h0000),
        .has_reset(1),
        .is_rand(1),
        .individually_accessible(0)
    );
  endfunction
endclass