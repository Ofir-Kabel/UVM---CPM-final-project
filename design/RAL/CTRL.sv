`include "top_defs.svh"

class CTRL extends uvm_reg;
  `uvm_object_utils(CTRL)

  rand uvm_reg_field ENABLE;
  rand uvm_reg_field SOFT_RST;

  // Constructor
  function new(string name = "CTRL");
    // Name, bits, coverage support
    super.new(name, REG_DATA_WIDTH, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    ENABLE   = uvm_reg_field::type_id::create("Enable");
    SOFT_RST = uvm_reg_field::type_id::create("SOFT_RST");

    ENABLE.configure(.parent(this), .size(1), .lsb_pos(0), .access("RW"), .volatile(0), .reset(1'b0),
                     .has_reset(1), .is_rand(1), .individually_accessible(0));

  //consider changing the volatile (mean the hardware can change its value without SW invovlment)
    SOFT_RST.configure(.parent(this), .size(1), .lsb_pos(1), .access("RW"), .volatile(0), .reset(1'b0),
                       .has_reset(1), .is_rand(1), .individually_accessible(0));

  endfunction
endclass
