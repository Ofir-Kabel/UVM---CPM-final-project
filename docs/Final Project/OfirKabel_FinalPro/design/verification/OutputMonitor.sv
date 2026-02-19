class OutputMonitor extends uvm_monitor;


  //Factory registration
  `uvm_component_utils(OutputMonitor)

  //Properties
  virtual OutStreamInf m_vif;  // ממשק היציאה
  uvm_analysis_port #(MyStreamTxn) mon_ap;

  function new(string name = "OutputMonitor", uvm_component parent);
    super.new(name, parent);
    mon_ap = new("mon_ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual OutStreamInf)::get(this, "", "out_vif", m_vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for OutputMonitor")
  endfunction

  task run_phase(uvm_phase phase);
    MyStreamTxn txn;
    forever begin
      do begin
        @(posedge m_vif.cb_m);
      end while (m_vif.cb_m.out_valid !== 1'b1 || m_vif.cb_m.out_ready !== 1'b1);
      begin
        txn            = MyStreamTxn::type_id::create("txn");
        txn.in_valid   = m_vif.cb_m.out_valid;
        txn.in_ready   = m_vif.cb_m.out_ready;
        txn.in_id      = m_vif.cb_m.out_id;
        txn.in_payload = m_vif.cb_m.out_payload;
        txn.in_opcode  = m_vif.cb_m.out_opcode;

        `uvm_info("\nOUT_MON", $sformatf("TXN: %s", txn.sprint()), UVM_MEDIUM)

        //Broadcasting
        mon_ap.write(txn);
      end
    end
  endtask
endclass
