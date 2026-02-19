package top_defs;

  //RAL Interface Defs
  localparam int ADDR_WIDTH = 8;
  localparam int REG_DATA_WIDTH = 32;

  //I/O Interface Defs
  localparam int ID_WIDTH = 4;
  localparam int OPCODE_WIDTH = 4;
  localparam int PAYLOUT_WIDTH = 16;

  //REF_MODEL
  localparam int PASS = 0;
  localparam int XOR = 1;
  localparam int ADD = 2;
  localparam int ROT = 3;
endpackage
