class Subscriber extends uvm_subscriber #(MyStreamTxn);


  //Factory
  `uvm_component_utils(Subscriber)

  // Members
  MyStreamTxn m_txn_cov;
  RegBlock    m_reg_block;

  bit [1:0]   mode_mirror;
  bit drop_en_mirror;
  bit [3:0] drop_opcode_mirror;

  covergroup cg;
    //behavioral
    cp_drop: coverpoint (m_txn_cov.in_opcode == drop_opcode_mirror) && drop_en_mirror {
      bins dropped = {1}; 
    }
    //static
    cp_mode: coverpoint mode_mirror {
      bins b_pass = {PASS};
      bins b_xor = {XOR};
      bins b_add = {ADD};
      bins b_rot = {ROT};
      bins others = default;
    }

    cp_opcode: coverpoint m_txn_cov.in_opcode {
      bins op_vals[] = {[0 : OPCODE_WIDTH]}; bins others = default;
    }

    ms_cross: cross cp_opcode, cp_mode;
  endgroup

    // Constructor
  function new(string name = "Subscriber", uvm_component parent);
    super.new(name, parent);
    cg = new();
  endfunction

  //DONT NEED HERE BUILD PHASE BECAUSE THERE ARENT ANY COMPONENTS UNDER SUBSRIBER

  virtual function void write(MyStreamTxn t);
    //clonnig the transaction 
    if (!$cast(m_txn_cov, t.clone())) begin
      `uvm_error("COV", "Cast failed in write function")
      return;
    end

    //updating the mirror
    mode_mirror = m_reg_block.mode_reg.MODE_VAL.get_mirrored_value();
    drop_opcode_mirror = m_reg_block.drop_cfg_reg.DROP_OPCODE.get_mirrored_value();
    drop_en_mirror = m_reg_block.drop_cfg_reg.DROP_EN.get_mirrored_value();

    //sampling the transaction
    cg.sample();
    `uvm_info("COV", $sformatf(
              "Sampled Packet: Op=%0d Pay=%0h", m_txn_cov.in_opcode, m_txn_cov.in_payload),
              UVM_HIGH)
  endfunction
endclass
