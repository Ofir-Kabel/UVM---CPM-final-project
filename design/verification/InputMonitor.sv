class InputMonitor extends uvm_monitor;

  // 
  `uvm_component_utils(InputMonitor)

  // Members
  virtual InStreamInf m_in_vif;
  uvm_analysis_port #(MyStreamTxn) mon_ap;

  //Stall Covergroup
  covergroup stall_cg;
    option.per_instance = 1;
    cp_is_stalled: coverpoint (m_in_vif.in_valid && !m_in_vif.in_ready) {bins stalled = {1};}
  endgroup


  // Constructor
  function new(string name = "InputMonitor", uvm_component parent);
    super.new(name, parent);
    mon_ap   = new("mon_ap", this);
    stall_cg = new();
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual InStreamInf)::get(this, "", "in_vif", m_in_vif)) begin
      `uvm_fatal("NO_VIF", {
                 "Input Virtual interface must be set for: ", get_full_name(), ".m_in_vif"});
    end
  endfunction


  // Run Phase
  task run_phase(uvm_phase phase);
    MyStreamTxn txn;

    forever begin
      //waiting for the handshake execution and covering the stall
      // do begin
      //   @(posedge m_in_vif.cb_m);
      // end while (m_in_vif.in_valid !== 1'b1 || m_in_vif.in_ready !== 1'b1);
      // begin
      //   txn            = MyStreamTxn::type_id::create("txn");
      //   txn.in_valid   = m_in_vif.in_valid;
      //   txn.in_ready   = m_in_vif.in_ready;
      //   txn.in_id      = m_in_vif.in_id;
      //   txn.in_opcode  = m_in_vif.in_opcode;
      //   txn.in_payload = m_in_vif.in_payload;
      //   stall_cg.sample();
      //   `uvm_info("\nIN_MON", $sformatf("TXN: %s", txn.sprint()), UVM_MEDIUM)

      //   //Broadcasting
      //   mon_ap.write(txn);
      // end

        do begin@(posedge m_in_vif.cb_m);
        end while(m_in_vif.cb_m.in_valid !== 1'b1 || m_in_vif.cb_m.in_ready !== 1'b1);
       begin
        txn            = MyStreamTxn::type_id::create("txn");
        txn.in_valid   = m_in_vif.cb_m.in_valid;
        txn.in_ready   = m_in_vif.cb_m.in_ready;
        txn.in_id      = m_in_vif.cb_m.in_id;
        txn.in_opcode  = m_in_vif.cb_m.in_opcode;
        txn.in_payload = m_in_vif.cb_m.in_payload;
        stall_cg.sample();
        `uvm_info("\nIN_MON", $sformatf("TXN_sampled: %s", txn.sprint()), UVM_MEDIUM)

        //Broadcasting
        mon_ap.write(txn);
      end

    end
  endtask

endclass

