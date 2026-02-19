class MyRegTxn extends uvm_sequence_item;


  //Factory
  `uvm_object_utils(MyRegTxn)

  rand logic                      req;
  rand logic                      gnt;
  rand logic                      write_en;
  rand logic [    ADDR_WIDTH-1:0] addr;
//   rand logic [REG_DATA_WIDTH-1:0] wdata;
//   rand logic [REG_DATA_WIDTH-1:0] rdata;
  rand logic [REG_DATA_WIDTH-1:0] data;


  //Constraint
  // c_addr_align { addr % 4 == 0; } // אם הגישה היא במילים

  //Constructor
  function new(string name = "MyRegTxn");
    super.new(name);
  endfunction

//   function print(string name);
    
//   endfunction

endclass
