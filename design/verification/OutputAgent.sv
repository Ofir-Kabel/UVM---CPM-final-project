class OutputAgent extends uvm_agent;


  //Factory 
  `uvm_component_utils(OutputAgent)

  //Properties  
  OutputDriver    m_driver;
  OutputMonitor   m_monitor;
uvm_sequencer #(MyStreamTxn) m_sequencer;
  virtual OutStreamInf m_vif;

  function new(string name = "OutputAgent", uvm_component parent);
    super.new(name, parent);
  endfunction

  //Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    //Virtual interface "get"
    if (!uvm_config_db#(virtual OutStreamInf)::get(this, "", "out_vif", m_vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for OutputAgent")


    m_monitor = OutputMonitor::type_id::create("m_monitor", this);
    uvm_config_db#(virtual OutStreamInf)::set(this, "m_monitor", "out_vif", m_vif);

    //IS_ACTIVE
    if (get_is_active() == UVM_ACTIVE) begin
      m_driver    = OutputDriver::type_id::create("m_driver", this);
      m_sequencer = uvm_sequencer#(MyStreamTxn)::type_id::create("m_sequencer", this);
      uvm_config_db#(virtual OutStreamInf)::set(this, "m_driver", "out_vif", m_vif);
    end

  endfunction

  //Connect phase
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE) begin
      m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
    end
  endfunction
endclass
