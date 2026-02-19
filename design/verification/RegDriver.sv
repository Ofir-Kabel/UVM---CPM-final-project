class RegDriver extends uvm_driver #(MyRegTxn);

    
    //Factory
    `uvm_component_utils(RegDriver)

    //Properties
    virtual RegCtrlInf vif;

    //Constructor
    function new(string name ="RegDriver", uvm_component parent);
        super.new(name, parent);
    endfunction

    //Build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual RegCtrlInf)::get(this, "", "reg_vif", vif)) begin
            `uvm_fatal("NOVIF", "Virtual interface must be set for RegDriver")
        end
    endfunction

    //Run phase
    task run_phase(uvm_phase phase);
        forever begin
            //getting the transaction from sequencer
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask

    virtual task drive_item(MyRegTxn item);
        @(vif.cb);

        vif.cb.addr     <= item.addr;
        vif.cb.write_en <= item.write_en;
        vif.cb.req      <= 1'b1; 

        if (item.write_en) begin
            vif.cb.wdata <= item.data; 
        end else begin
            vif.cb.wdata <= '0;
        end

        wait(vif.cb.gnt === 1'b1); 

        @(vif.cb);
        vif.cb.req <= 1'b0;
        vif.cb.write_en <= 1'b0; 
    endtask
endclass