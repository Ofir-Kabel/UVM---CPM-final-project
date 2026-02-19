class InputAgent extends uvm_agent;

    
    //Dactory registration
    `uvm_component_utils(InputAgent)

    //Properties
    uvm_sequencer #(MyStreamTxn) m_sequencer;
    InputDriver                  m_driver;
    InputMonitor                 m_monitor;
    virtual InStreamInf m_vif;

    function new(string name = "InputAgent", uvm_component parent);
        super.new(name, parent);
    endfunction

    // Build Phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //Virtual interface "get" from config_db
        if (!uvm_config_db#(virtual InStreamInf)::get(this, "", "in_vif", m_vif)) begin
            `uvm_fatal("NO_VIF", "Input Virtual interface not set for InputAgent")
        end

        m_monitor = InputMonitor::type_id::create("m_monitor", this);
        uvm_config_db#(virtual InStreamInf)::set(this, "m_monitor", "in_vif", m_vif);

        //IS_ACTIVE - creating driver and sequencer
        if (get_is_active() == UVM_ACTIVE) begin
            m_driver    = InputDriver::type_id::create("m_driver", this);
            m_sequencer = uvm_sequencer#(MyStreamTxn)::type_id::create("m_sequencer", this);

            uvm_config_db#(virtual InStreamInf)::set(this, "m_driver", "in_vif", m_vif);
        end
    endfunction

    // Connect Phase
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        //driver - sequencer connection
        if (get_is_active() == UVM_ACTIVE) begin
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
        end
    endfunction
endclass