class OutputDriver extends uvm_driver #(MyStreamTxn);

  // Factory registration
  `uvm_component_utils(OutputDriver)

  // Members
  virtual OutStreamInf m_out_vif;
  int latency_out;


  // Constructor
  function new(string name = "OutputDriver", uvm_component parent);
    super.new(name, parent);
    latency_out = 0;
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual OutStreamInf)::get(this, "", "out_vif", m_out_vif)) begin
      `uvm_fatal("NO_VIF", {
                 "Output Virtual interface must be set for: ", get_full_name(), ".m_out_vif"});
    end

  endfunction

  // Run Phase
  task run_phase(uvm_phase phase);
    MyStreamTxn req;

    //initialization
    @(m_out_vif.cb_d);
    m_out_vif.cb_d.out_ready <= 1'b0;

    forever begin
      seq_item_port.get_next_item(req);
      drive_response(req);
      seq_item_port.item_done();
      @(m_out_vif.cb_d);
    end
  endtask

  virtual task drive_response(MyStreamTxn txn);
    int latency_err_cnt = 0;
    //Output cnt
    fork
      //after how many cycles rasing out_ready
      begin
        repeat (txn.delay_cycles) begin
          @(posedge m_out_vif.cb_d);
        end
        m_out_vif.cb_d.out_ready <= 1'b1;

        do begin
          @(posedge m_out_vif.cb_d);
          latency_err_cnt += 1;
        end while (m_out_vif.cb_d.out_ready !== 1'b1 || m_out_vif.cb_d.out_valid !== 1'b1);
        m_out_vif.cb_d.out_ready <= 1'b0;
      end

      begin
        while (m_out_vif.cb_d.out_valid !== 1'b1) begin
          @(posedge m_out_vif.cb_d);
          latency_err_cnt += 1;
        end
        latency_out = latency_err_cnt;
      end
    join
  endtask

endclass
