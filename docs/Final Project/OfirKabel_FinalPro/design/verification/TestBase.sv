class TestBase extends uvm_test;
  //Factory
  `uvm_component_utils(TestBase)

  // Properties
  MyEnv env;
  RegBlock m_reg_block;
  SmartInjectionCallback my_cb;

  rand bit [3:0] drop_opcode;

  rand bit cb_corner_enable;
  rand int cb_corner_rate;
  rand bit cb_drop_enable;
  rand int cb_drop_rate;


  // Constraint: default to a reasonable number
  constraint cb_corner_enable_c {soft cb_corner_enable == 0;}
  constraint cb_drop_enable_c {soft cb_drop_enable == 0;}
    constraint cb_corner_rate_c {soft cb_corner_rate == 20;}
  constraint cb_drop_rate_c {soft cb_drop_rate == 20;}

  //Constructor
  function new(string name = "TestBase", uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build Phase
  function void build_phase(uvm_phase phase);
    m_reg_block = RegBlock::type_id::create("m_reg_block");
    m_reg_block.build();  //buildong the subcomponents of RegBlock
    uvm_config_db#(RegBlock)::set(this, "env", "m_reg_block", m_reg_block);

    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.m_in_agent", "is_active", UVM_ACTIVE);
    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.m_out_agent", "is_active", UVM_ACTIVE);
    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.m_reg_agent", "is_active", UVM_ACTIVE);

    super.build_phase(phase);

    env   = MyEnv::type_id::create("env", this);

    //Callback creation
    my_cb = SmartInjectionCallback::type_id::create("my_cb", this);
  endfunction


  //Connect phase - Callback Input Driver
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    uvm_callbacks#(InputDriver, SmartInjectionCallback)::add(env.m_in_agent.m_driver, my_cb);
  endfunction



  // Run phase
  task run_phase(uvm_phase phase);
    SeqVirtual vseq;

    phase.raise_objection(this);

    // Virtual Sequence - Object therefor creating here
    vseq                            = SeqVirtual::type_id::create("vseq");

    // connecting between the seq and the reg_block in the VSEQ and ENV 
    vseq.in_pac_sequncer            = env.m_in_agent.m_sequencer;
    vseq.out_pac_sequncer           = env.m_out_agent.m_sequencer;
    vseq.reg_model                  = env.m_reg_block;

    //Callback Control
    my_cb.enable_payload_corner = cb_corner_enable;
    my_cb.enable_drop_injection     = cb_drop_enable;

    //VSEQ Randomization
    if (!vseq.randomize()) begin
      `uvm_fatal("TEST", "Randomization failed for Virtual Sequence")
    end

    // null because it doesnt connect directly to sequencer
    vseq.start(null);

    // ending the simulation
    phase.drop_objection(this);
  endtask

endclass
