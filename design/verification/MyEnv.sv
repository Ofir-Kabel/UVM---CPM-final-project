class MyEnv extends uvm_env;


  //Factory  
  `uvm_component_utils(MyEnv)

  //Properties
  InputAgent                    m_in_agent;
  OutputAgent                   m_out_agent;
  RegAgent                      m_reg_agent;
  RefModel                      m_ref_model;
  MyScoreboard                  m_scoreboard;
  Subscriber                    m_subscriber;
  RegBlock                      m_reg_block;
  RegAdapter                    m_adapter;
  uvm_reg_predictor #(MyRegTxn) m_predictor;

  function new(string name = "MyEnv", uvm_component parent);
    super.new(name,parent);
  endfunction


  //Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    m_in_agent = InputAgent::type_id::create("m_in_agent", this);
    m_out_agent = OutputAgent::type_id::create("m_out_agent", this);
    m_reg_agent = RegAgent::type_id::create("m_reg_agent", this);
    m_ref_model = RefModel::type_id::create("m_ref_model", this);
    m_scoreboard = MyScoreboard::type_id::create("m_scoreboard", this);
    m_subscriber = Subscriber::type_id::create("m_subscriber", this);
    m_adapter = RegAdapter::type_id::create("m_adapter");
    m_predictor = uvm_reg_predictor#(MyRegTxn)::type_id::create("m_predictor", this);

    if (!uvm_config_db#(RegBlock)::get(this, "", "m_reg_block", m_reg_block)) begin
      `uvm_fatal("CONFIG", "Cannot get m_reg_block")
    end
  endfunction

  //Connect phase
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    //delivering the RegBlock to the other components 
    if (m_reg_block == null) begin
        `uvm_fatal("ENV_CONNECT", "m_reg_block is NULL! Check TestBase config_db set.")
    end
    m_ref_model.reg_model  = m_reg_block;
    m_scoreboard.reg_model = m_reg_block;


    // IN_MON -> REF
    m_in_agent.m_monitor.mon_ap.connect(m_ref_model.in_ap);

    // IN_MON -> SUB
    m_in_agent.m_monitor.mon_ap.connect(m_subscriber.analysis_export);

    //REG_BLOCK - SUB CONNECTION
    m_subscriber.m_reg_block = m_reg_block;

    // REF -> SCB (in+drop)
    m_ref_model.out_ap.connect(m_scoreboard.ref_export);
    m_ref_model.drop_ap.connect(m_scoreboard.drop_export);

    // OUT_MON -> SCB(out)
    m_out_agent.m_monitor.mon_ap.connect(m_scoreboard.out_export);

    if (m_reg_block.default_map != null) begin

      //RegModel -> Adapter -> Sequencer, we already declered a map in the RegBlock
      m_reg_block.default_map.set_sequencer(m_reg_agent.m_sequencer, m_adapter);
      m_predictor.map = m_reg_block.default_map;  //look for info in this specific map
      m_predictor.adapter = m_adapter;                //the predictor has an handle of adpater inside so he can use its methods

      //REG_MON - PRE connection
      m_reg_agent.m_monitor.ap.connect(m_predictor.bus_in);
    end

  endfunction
endclass
