class OutputDriverStress extends OutputDriver;

  // Factory registration
  `uvm_component_utils(OutputDriverStress)

  rand logic [2:0] stress_cycles;

  constraint stress_c {stress_cycles inside {[5 : 10]};}

  // Constructor
  function new(string name = "OutputDriverStress", uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction


  virtual task drive_response(MyStreamTxn txn);

    //randomization
    void'(this.randomize(stress_cycles));
    `uvm_info("STRESS_DRV", $sformatf(
                                "Applying Backpressure: Waiting %0d cycles before asserting Ready",
                                stress_cycles), UVM_HIGH)

    //Waiting for valid go high   
    do begin
      @(posedge m_out_vif.cb_d);
    end while (m_out_vif.cb_d.out_valid !== 1'b1);

    //make the dut wait for ready
    repeat (stress_cycles) @(m_out_vif.cb_d);
    m_out_vif.cb_d.out_ready <= 1'b1;

    do begin
      @(posedge m_out_vif.cb_d);
    end while (m_out_vif.cb_d.out_valid !== 1'b1 || m_out_vif.cb_d.out_ready !== 1'b1);

    m_out_vif.cb_d.out_ready <= 1'b0;

  endtask

endclass
