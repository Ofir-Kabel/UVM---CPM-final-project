`timescale 1ns / 1ns

`include "top_defs.svh"
import class_pkg::*;

module tb_top;

  // ===========================================================================
  //  Signals Generation (Clock & Reset)
  // ===========================================================================
  logic clk;
  logic rst;


  // ===========================================================================
  //  Interface Instantiations
  // ===========================================================================
  InStreamInf in_if (
      .clk(clk),
      .rst(rst)
  );
  OutStreamInf out_if (
      .clk(clk),
      .rst(rst)
  );
  RegCtrlInf reg_if (.clk(clk));

  // ===========================================================================
  // DUT Connection (Instantiating the RTL)
  // ===========================================================================
  cpm u_dut (
      .clk(clk),
      .rst(rst),

      // --- Stream Input Interface Connection ---
      .in_valid  (in_if.in_valid),
      .in_ready  (in_if.in_ready),
      .in_id     (in_if.in_id),
      .in_opcode (in_if.in_opcode),
      .in_payload(in_if.in_payload),

      // --- Stream Output Interface Connection ---
      .out_valid  (out_if.out_valid),
      .out_ready  (out_if.out_ready),
      .out_id     (out_if.out_id),
      .out_opcode (out_if.out_opcode),
      .out_payload(out_if.out_payload),

      // --- Register Control Interface Connection ---
      .req     (reg_if.req),
      .gnt     (reg_if.gnt),
      .write_en(reg_if.write_en),
      .addr    (reg_if.addr),
      .wdata   (reg_if.wdata),
      .rdata   (reg_if.rdata)
  );

  //clk
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  //rst
  initial begin
    rst = 1;
    #20;
    rst = 0;
  end

  // ===========================================================================
  // UVM Start Up
  // ===========================================================================
  initial begin

    //Config db "set"
    uvm_config_db#(virtual InStreamInf)::set(null, "*", "in_vif", in_if);
    uvm_config_db#(virtual OutStreamInf)::set(null, "*", "out_vif", out_if);
    uvm_config_db#(virtual RegCtrlInf)::set(null, "*", "reg_vif", reg_if);

    //print format on terminal
    $timeformat(-9, 2, " ns", 10);

    run_test();
  end

endmodule
