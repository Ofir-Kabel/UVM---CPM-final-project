`include "top_defs.svh"

class DROP_CFG extends uvm_reg;
  `uvm_object_utils(DROP_CFG)

  rand uvm_reg_field DROP_EN;
  rand uvm_reg_field DROP_OPCODE;

  // Constructor
  function new(string name = "DROP_CFG");
    super.new(name, REG_DATA_WIDTH, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    DROP_EN = uvm_reg_field::type_id::create("DROP_EN");
    DROP_OPCODE = uvm_reg_field::type_id::create("DROP_OPCODE");

    // Bit [0]
    DROP_EN.configure(
        .parent(this),
        .size(1),
        .lsb_pos(0),
        .access("RW"),
        .volatile(0),
        .reset(1'b0),
        .has_reset(1),
        .is_rand(1),
        .individually_accessible(0)
    );

    // Bits [7:4]
    DROP_OPCODE.configure(
        .parent(this),
        .size(4),
        .lsb_pos(4),            // Starts at bit 4 (bits 1-3 are reserved)
        .access("RW"),
        .volatile(0),
        .reset(4'b0000),
        .has_reset(1),
        .is_rand(1),
        .individually_accessible(0)
    );
  endfunction
endclass