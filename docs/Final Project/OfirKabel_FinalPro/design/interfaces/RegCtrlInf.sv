`timescale 1ns / 1ns

`include "top_defs.svh"

interface RegCtrlInf (
    input logic clk
);
  logic req;
  logic gnt;
  logic write_en;
  logic [ADDR_WIDTH-1:0] addr;
  logic [REG_DATA_WIDTH-1:0] wdata;
  logic [REG_DATA_WIDTH-1:0] rdata;

//Clocking Blocks
  clocking cb @(posedge clk);
    default input #1ns output #2ns;
    output req, write_en, addr, wdata;
    input gnt, rdata;
  endclocking

//Modports
  modport mon_md(clocking cb);
  modport drv_md(clocking cb);



endinterface  //RegCtrlInf
