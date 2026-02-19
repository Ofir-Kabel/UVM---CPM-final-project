`include "top_defs.svh"

class STATUS extends uvm_reg;
  `uvm_object_utils(STATUS)

  uvm_reg_field BUSY; // Not rand because it is RO

  // Constructor
  function new(string name = "STATUS");
    super.new(name, REG_DATA_WIDTH, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    BUSY = uvm_reg_field::type_id::create("BUSY");

    BUSY.configure(
        .parent(this),
        .size(1),
        .lsb_pos(0),
        .access("RO"),      // Read Only
        .volatile(1),       // Volatile because HW changes it
        .reset(1'b0),
        .has_reset(1),
        .is_rand(0),        // Cannot randomize RO
        .individually_accessible(0)
    );
  endfunction
endclass