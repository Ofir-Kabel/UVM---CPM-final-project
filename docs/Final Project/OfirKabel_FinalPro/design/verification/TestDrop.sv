class TestDrop extends TestBase;
  `uvm_component_utils(TestDrop)

  function new(string name = "TestDrop", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);    
    super.build_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    SeqVirtual vseq;
    phase.raise_objection(this);

    //Sequence creation and connection
    vseq = SeqVirtual::type_id::create("vseq");
    vseq.in_pac_sequncer  = env.m_in_agent.m_sequencer;
    vseq.out_pac_sequncer = env.m_out_agent.m_sequencer;
    vseq.reg_model        = env.m_reg_block;


    //we want only DROP pkg
    cb_corner_enable = 0;
    cb_corner_rate = 0;

    //enables callback for dropping 
    cb_drop_enable = 1;
    cb_drop_rate = 70;
    my_cb.reg_model = m_reg_block;

    // my_cb.target_drop_opcode = m_reg_block.drop_cfg_reg.DROP_OPCODE.get_mirrored_value();

    //Callback Control - exteds from TestBase
    my_cb.enable_payload_corner = cb_corner_enable;
    my_cb.enable_drop_injection     = cb_drop_enable;
    my_cb.payload_corner_rate = cb_corner_rate;
    my_cb.drop_injection_rate     = cb_drop_rate;

    //VSEQ Randomization
    if (!vseq.randomize() with {
        //rand_mode == {0,2};
        rand_drop_en == 1; 
        rand_loop == 10;
        rand_packets == 10;      
        stress_enable == 1;
    }) `uvm_fatal("TEST", "Randomization failed");

    vseq.start(null);
    phase.drop_objection(this);
  endtask
endclass