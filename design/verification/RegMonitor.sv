class RegMonitor extends uvm_monitor;


  //Factory
  `uvm_component_utils(RegMonitor)

  //Properties
  virtual RegCtrlInf vif;
  uvm_analysis_port #(MyRegTxn) ap;

  //Constructor
  function new(string name = "RegMonitor", uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  //Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual RegCtrlInf)::get(this, "", "reg_vif", vif)) begin
      `uvm_fatal("NOVIF", "Virtual interface must be set for RegMonitor")
    end
  endfunction

  //Run phase
  task run_phase(uvm_phase phase);
    MyRegTxn item;

    forever begin
      @(vif.cb);
      if (vif.req === 1'b1 && vif.gnt === 1'b1) begin
        item          = MyRegTxn::type_id::create("item");
        item.addr     = vif.addr;
        item.write_en = vif.write_en;

        if (item.write_en) begin
          item.data = vif.wdata;
          ap.write(item);

        end else begin
          @(vif.cb);  //waiting for the rdata to stable
          item.data = vif.rdata;
          ap.write(item);
        end
      end
    end
  endtask
endclass
