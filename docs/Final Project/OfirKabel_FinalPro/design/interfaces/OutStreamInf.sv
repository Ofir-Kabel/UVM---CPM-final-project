`timescale 1ns / 1ns

`include "top_defs.svh"

interface OutStreamInf (
    input logic clk,
    input logic rst
);
  logic out_valid;
  logic out_ready;
  logic [ID_WIDTH-1:0] out_id;
  logic [OPCODE_WIDTH-1:0] out_opcode;
  logic [PAYLOUT_WIDTH-1:0] out_payload;

//Clocking Blocks
  clocking cb_d @(posedge clk);
    default input #1ns output #2ns;
    output out_ready;
    input out_valid, out_id, out_opcode, out_payload;
  endclocking

  
//Clocking Blocks
  clocking cb_m @(posedge clk);
    default input #1ns output #2ns;
    input out_valid, out_id, out_opcode, out_payload, out_ready;
  endclocking

//Modports
  modport mon_md(clocking cb_d);
  modport drv_md(clocking cb_m);

//===================
//      SVA
//===================

  //data should be stable until valid&&ready
  property output_data_stability_p;
    @(posedge clk) disable iff (rst) (out_valid && !out_ready) |-> ##1 $stable({out_id, out_opcode, out_payload});
  endproperty

  ASSERT_OUT_DATA_STABLE :
  assert property (output_data_stability_p)
  else `uvm_error("SVA", "Violation: Output Data changed during stall (Valid=1, Ready=0)");

  //valid remains high until DUT is ready
  property output_valid_stability_p;
    @(posedge clk) disable iff (rst) (out_valid && !out_ready) |-> ##1 out_valid;
  endproperty

  ASSERT_OUT_VALID_STABLE :
  assert property (output_valid_stability_p)
  else `uvm_error("SVA", "Violation: Output Valid dropped before handshake (Valid=1, Ready=0)");

  // //valid remains high until DUT is ready
  // property output_handshake_deassert_p;
  //   @(posedge clk) disable iff (rst) (out_valid && out_ready) |=> ##1 (!out_valid && !out_ready);
  // endproperty

  // ASSERT_OUT_HANDSHAKE_DEASSERT :
  // assert property (output_handshake_deassert_p)
  // else `uvm_error("SVA", "Violation: Output Valid doesnt deassert properly (Valid=1, Ready=0)");
endinterface  //OutStreamInf