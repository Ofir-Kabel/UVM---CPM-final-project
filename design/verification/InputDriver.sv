typedef class SmartInjectionCallback;

class InputDriver extends uvm_driver #(MyStreamTxn);

  //Callbacks
  `uvm_register_cb(InputDriver, SmartInjectionCallback)

  // Factory registration
  `uvm_component_utils(InputDriver)

  // Members
  virtual InStreamInf m_in_vif;

  // Constructor
  function new(string name = "InputDriver", uvm_component parent);
    super.new(name, parent);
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
    MyStreamTxn req;

    //initialization
    @(posedge m_in_vif.cb_d);
    m_in_vif.cb_d.in_valid <= 1'b0;

    forever begin
      seq_item_port.get_next_item(req);
      drive_item(req);
      seq_item_port.item_done();
    end

  endtask

  virtual task drive_item(MyStreamTxn txn);

    // transmit the data on the same clk edge of valid && ready
    @(posedge m_in_vif.cb_d);

    //Callback
    `uvm_do_callbacks(InputDriver, SmartInjectionCallback, pre_drive(this, txn))

    `uvm_info("\nIN_DRV", $sformatf("TXN_loading: %s", txn.sprint()), UVM_MEDIUM)
    m_in_vif.cb_d.in_id      <= txn.in_id;
    m_in_vif.cb_d.in_payload <= txn.in_payload;
    m_in_vif.cb_d.in_opcode  <= txn.in_opcode;

    //delay
    repeat(txn.delay_cycles)@(posedge m_in_vif.cb_d);
    m_in_vif.cb_d.in_valid   <= 1'b1;

  //waiting for handshake
    do begin
      @(posedge m_in_vif.cb_d);
    end while (m_in_vif.cb_d.in_ready !== 1'b1 || m_in_vif.in_valid !== 1'b1);
    `uvm_info("\nIN_DRV", $sformatf("TXN_transmited: %s", txn.sprint()), UVM_MEDIUM)
    m_in_vif.cb_d.in_valid <= 1'b0;

  endtask
endclass
