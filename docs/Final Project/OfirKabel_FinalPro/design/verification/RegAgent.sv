class RegAgent extends uvm_agent;

    
    //Factory
    `uvm_component_utils(RegAgent)

    //Properties
    uvm_sequencer #(MyRegTxn) m_sequencer; 
    RegDriver                m_driver;    
    RegMonitor               m_monitor;   
    virtual RegCtrlInf vif;

    //Constructor
    function new(string name = "RegAgent", uvm_component parent);
        super.new(name, parent);
    endfunction

    // Build Phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //Virtual Interface
        if (!uvm_config_db#(virtual RegCtrlInf)::get(this, "", "reg_vif", vif)) begin
            `uvm_fatal("NOVIF", {"Virtual interface must be set for: ", get_full_name(), ".vif"});
        end

        //Monitor creation and connect
        m_monitor = RegMonitor::type_id::create("m_monitor", this);
        uvm_config_db#(virtual RegCtrlInf)::set(this, "m_monitor", "reg_vif", vif);

        //IS_ACTIVE
        if (get_is_active() == UVM_ACTIVE) begin
            m_driver    = RegDriver::type_id::create("m_driver", this);
            m_sequencer = uvm_sequencer#(MyRegTxn)::type_id::create("m_sequencer", this);
            uvm_config_db#(virtual RegCtrlInf)::set(this, "m_driver", "reg_vif", vif);
        end
    endfunction

    // Connect Phase 
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        //IS_ACTIVE connecting between driver to sequencer
        if (get_is_active() == UVM_ACTIVE) begin
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
        end
    endfunction

endclass