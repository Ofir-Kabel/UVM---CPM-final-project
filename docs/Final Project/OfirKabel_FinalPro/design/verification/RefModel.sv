class RefModel extends uvm_component;

    
    //Factory
    `uvm_component_utils(RefModel)

    uvm_analysis_imp #(MyStreamTxn, RefModel) in_ap; 
    uvm_analysis_port #(MyStreamTxn) out_ap;
    uvm_analysis_port #(MyStreamTxn) drop_ap;
    MyStreamTxn exp_txn;

    //RAL handle
    RegBlock reg_model;

    //configuration handles
    bit [1:0]  cfg_mode;
    bit        cfg_drop_en;
    bit [3:0]  cfg_drop_opcode;
    bit [15:0] cfg_mask;
    // bit [15:0] cfg_rot_const;
    bit [15:0] cfg_add_const;
    
    function new(string name = "RefModel", uvm_component parent);
        super.new(name, parent);
        in_ap = new("in_ap", this);
        out_ap    = new("out_ap", this);
        drop_ap = new("drop_ap",this);
    endfunction

    virtual function void write(MyStreamTxn txn);
        
        //Check Reg Valid
        if (reg_model == null) begin
             `uvm_fatal("REF_MODEL", "Register model handle is NULL!")
        end

        //getting mirrors values from the RAL model to use in the reference model logic
        cfg_mode        = reg_model.mode_reg.MODE_VAL.get_mirrored_value();
        cfg_drop_en     = reg_model.drop_cfg_reg.DROP_EN.get_mirrored_value();
        cfg_drop_opcode = reg_model.drop_cfg_reg.DROP_OPCODE.get_mirrored_value();
        cfg_mask        = reg_model.params_reg.MASK.get_mirrored_value();
        cfg_add_const   = reg_model.params_reg.ADD_CONST.get_mirrored_value(); 
        // cfg_rot_const   = reg_model.params_reg.ADD_CONST.get_mirrored_value(); 

        //Drop logic
        if (cfg_drop_en && (txn.in_opcode == cfg_drop_opcode)) begin
            `uvm_info("REF_MODEL", $sformatf("Packet Dropped per config: ID:%0h, Payload:%0h, Opcode=%0h",txn.in_id ,txn.in_payload ,txn.in_opcode), UVM_HIGH)
            drop_ap.write(txn); //should be write_drop() in SCB? No Because its already cinnected to the drop_ap
            return; 
        end

        $cast(exp_txn, txn.clone());

        case (cfg_mode)
            PASS: exp_txn.in_payload = txn.in_payload;                                  // PASS
            XOR: exp_txn.in_payload = txn.in_payload ^ cfg_mask;                        // XOR
            ADD: exp_txn.in_payload = txn.in_payload + cfg_add_const;                   // ADD
            ROT: exp_txn.in_payload = (txn.in_payload << 4) | (txn.in_payload >> 12);   // ROT
            default: `uvm_error("REF_MODEL", "Undefined MODE")
        endcase

        `uvm_info("REF_MODEL", $sformatf("Transformed Packet:ID:%0h In_payload=%0h Out_payload=%0h Mode=%0d", 
                  txn.in_id,txn.in_payload, exp_txn.in_payload, cfg_mode), UVM_HIGH)

        // sending SCB
        out_ap.write(exp_txn);//should be write_ref() in SCB? No Because its already cinnected to the out_ap
        
    endfunction
endclass