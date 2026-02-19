`include "top_defs.svh"

class RegBlock extends uvm_reg_block;
  `uvm_object_utils(RegBlock)

  // 1. Declare handles for all registers
  rand CTRL     ctrl_reg;
  rand MODE     mode_reg;
  rand PARAMS   params_reg;
  rand DROP_CFG drop_cfg_reg;

  // Status and Counters are usually RO (Read-Only) from SW perspective,
  // but we declare them as 'rand' in the block context for consistency,
  // even though their fields have 'is_rand(0)'.
  rand STATUS   status_reg;
  rand COUNT    count_in_reg;
  rand COUNT    count_out_reg;
  rand COUNT    dropped_count_reg;

  // Constructor
  function new(string name = "RegBlock");
    super.new(name, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    // ----------------------------------------------------------------
    // 2. Create, Configure and Build each register
    // ----------------------------------------------------------------

    // --- CTRL (0x00) ---
    ctrl_reg = CTRL::type_id::create("ctrl_reg");
    ctrl_reg.configure(this);
    ctrl_reg.build();

    // --- MODE (0x04) ---
    mode_reg = MODE::type_id::create("mode_reg");
    mode_reg.configure(this);
    mode_reg.build();

    // --- PARAMS (0x08) ---
    params_reg = PARAMS::type_id::create("params_reg");
    params_reg.configure(this);
    params_reg.build();

    // --- DROP_CFG (0x0C) ---
    drop_cfg_reg = DROP_CFG::type_id::create("drop_cfg_reg");
    drop_cfg_reg.configure(this);
    drop_cfg_reg.build();

    // --- STATUS (0x10) ---
    status_reg = STATUS::type_id::create("status_reg");
    status_reg.configure(this);
    status_reg.build();

    // --- COUNT_IN (0x14) ---
    count_in_reg = COUNT::type_id::create("count_in_reg");
    count_in_reg.configure(this);
    count_in_reg.build();

    // --- COUNT_OUT (0x18) ---
    count_out_reg = COUNT::type_id::create("count_out_reg");
    count_out_reg.configure(this);
    count_out_reg.build();

    // --- DROPPED_COUNT (0x1C) ---
    dropped_count_reg = COUNT::type_id::create("dropped_count_reg");
    dropped_count_reg.configure(this);
    dropped_count_reg.build();

    // ----------------------------------------------------------------
    // 3. Create Map & Add Registers
    // ----------------------------------------------------------------

    // Create Map: name, base_addr, bus_width (4 bytes = 32 bits), endianness
    default_map = create_map("default_map", 'h0, 4, UVM_LITTLE_ENDIAN);

    // Add registers to map with their specific Offset and Access rights
    // Syntax: add_reg(reg_handle, offset, access_policy)

    default_map.add_reg(ctrl_reg, 'h00, "RW");
    default_map.add_reg(mode_reg, 'h04, "RW");
    default_map.add_reg(params_reg, 'h08, "RW");
    default_map.add_reg(drop_cfg_reg, 'h0C, "RW");

    // Read-Only registers
    default_map.add_reg(status_reg, 'h10, "RO");
    default_map.add_reg(count_in_reg, 'h14, "RO");
    default_map.add_reg(count_out_reg, 'h18, "RO");
    default_map.add_reg(dropped_count_reg, 'h1C, "RO");

    // Finalize the model structure
    lock_model();
  endfunction
endclass
