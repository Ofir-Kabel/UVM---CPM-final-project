`timescale 1ns / 1ns

`include "top_defs.svh"

interface InStreamInf (
    input logic clk,
    input logic rst
);
  logic in_valid;
  logic in_ready;
  logic [ID_WIDTH-1:0] in_id;
  logic [OPCODE_WIDTH-1:0] in_opcode;
  logic [PAYLOUT_WIDTH-1:0] in_payload;

  //Clocking Blocks
  clocking cb_d @(posedge clk);
    default input #1ns output #2ns;
    output in_valid, in_id, in_opcode, in_payload;
    input in_ready;
  endclocking

  clocking cb_m @(posedge clk);
    default input #1ns output #2ns;
    input in_valid, in_id, in_opcode, in_payload, in_ready;
  endclocking

  //Modports
  modport mon_md(clocking cb_m);
  modport drv_md(clocking cb_d);

  //===================
  //      SVA
  //===================

  //data should be stable until valid&&ready
  property input_data_stability_p;
    @(posedge clk) disable iff (rst) (in_valid && !in_ready) |-> ##1 $stable({in_id, in_opcode, in_payload});
  endproperty

  ASSERT_IN_DATA_STABLE :
  assert property (input_data_stability_p)
  else `uvm_error("SVA", "Violation: Input Data changed during stall (Valid=1, Ready=0)");

  //valid remains high until DUT is ready
  property input_valid_stability_p;
    @(posedge clk) disable iff (rst) (in_valid && !in_ready) |-> ##1 in_valid;
  endproperty

  ASSERT_IN_VALID_STABLE :
  assert property (input_valid_stability_p)
  else `uvm_error("SVA", "Violation: Input Valid dropped before handshake (Valid=1, Ready=0)");

  // //valid remains high until DUT is ready
  // property input_handshake_deassert_p;
  //   @(posedge clk) disable iff (rst) (in_valid && in_ready) |=> ##1 (!in_valid && !in_ready);
  // endproperty

  // ASSERT_IN_HANDSHAKE_DEASSERT :
  // assert property (input_handshake_deassert_p)
  // else `uvm_error("SVA", "Violation: Input Valid doesnt deassert properly (Valid=1, Ready=0)");

endinterface  //InStreamInf
