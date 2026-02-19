class RegAdapter extends uvm_reg_adapter;

    
    //Factory
    `uvm_object_utils(RegAdapter)

    function new(string name = "RegAdapter");
        super.new(name);
        
        // הגדרות חשובות ל-RAL:
        supports_byte_enable = 0; // הפרוטוקול שלנו לא תומך בגישה לחלקי מילה (Byte Enables)
        provides_responses   = 0; // הפרוטוקול לא מחזיר תשובות בערוץ נפרד (כמו ב-AXI)
    endfunction

    //Converting the reg_cmd to transaction
    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw); //const ref[?]
        MyRegTxn cmd = MyRegTxn::type_id::create("cmd");

        if (rw.kind == UVM_WRITE)
            cmd.write_en = 1'b1;
        else
            cmd.write_en = 1'b0;

        cmd.addr = rw.addr;
        cmd.data = rw.data;
        return cmd;
    endfunction

    //Converting the transaction to reg_cmd
    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
        MyRegTxn cmd;

        //IF CMD and bus_item aren't from the same type
        if (!$cast(cmd, bus_item)) begin
            `uvm_fatal("NOT_CTL_CMD", "Bus cmd is not of type MyRegTxn")
            return;
        end

        rw.kind = (cmd.write_en) ? UVM_WRITE : UVM_READ;
        rw.addr = cmd.addr;
        rw.data = cmd.data;
        rw.status = UVM_IS_OK;
    endfunction


endclass