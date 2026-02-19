

`uvm_analysis_imp_decl(_ref)  // REF
`uvm_analysis_imp_decl(_out)  // OUT_MON
`uvm_analysis_imp_decl(_drop)  // REF

class MyScoreboard extends uvm_scoreboard;
  `uvm_component_utils(MyScoreboard)

  // Properties
  RegBlock reg_model;
  uvm_analysis_imp_ref #(MyStreamTxn, MyScoreboard) ref_export;
  uvm_analysis_imp_out #(MyStreamTxn, MyScoreboard) out_export;
  uvm_analysis_imp_drop #(MyStreamTxn, MyScoreboard) drop_export;

  MyStreamTxn actual_trans;

  MyStreamTxn expected_q[$];

  // Counters
  int packets_matched = 0;
  int packets_mismatched = 0;

  // Shadow Counters (out count)
  int my_count_in = 0;
  int my_count_out = 0;
  int my_dropped = 0;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ref_export  = new("ref_export", this);
    out_export  = new("out_export", this);
    drop_export = new("drop_export", this);  // יצירת הפורט החדש
  endfunction

  // ------------------------------------------------------------------------
  // Helper Function: Print Queue Content
  // ------------------------------------------------------------------------
  function void print_queue_content(string context_msg = "");
    string msg;
    msg = $sformatf("\n\n[SCB_DUMP] --- %s ---\n", context_msg);
    msg = {msg, $sformatf("Queue Size: %0d\n", expected_q.size())};
    msg = {msg, "+-----+------+--------+--------+\n"};
    msg = {msg, "| IDX |  ID  | OPCODE | PAYLOAD|\n"};
    msg = {msg, "+-----+------+--------+--------+\n"};

    if (expected_q.size() == 0) begin
      msg = {msg, "|      EMPTY QUEUE             |\n"};
    end else begin
      foreach (expected_q[i]) begin
        msg = {
          msg,
          $sformatf(
              "| %3d | %4h |  %4h  |  %4h  |\n",
              i,
              expected_q[i].in_id,
              expected_q[i].in_opcode,
              expected_q[i].in_payload
          )
        };
      end
    end
    msg = {msg, "+-----+------+--------+--------+\n"};

    // הדפסה ברמת חומרה נמוכה כדי שתמיד נראה את זה בדיבאג
    `uvm_info("SCB_Q_DUMP", msg, UVM_LOW)
  endfunction

  //REF write trans
  function void write_ref(MyStreamTxn txn);
    MyStreamTxn cloned_txn;
    $cast(cloned_txn, txn.clone());

    expected_q.push_back(cloned_txn);
    my_count_in++;

    `uvm_info("SCB", $sformatf("Expected Packet Added. Queue: %0d", expected_q.size()), UVM_MEDIUM)
  endfunction


  function void write_drop(MyStreamTxn txn);
  MyStreamTxn exp_drop;
    //dropped are counted as input & drop transactoins
    my_count_in++;
    my_dropped++;

    `uvm_info("SCB", "Drop Notification Received via write_drop", UVM_HIGH)
    if (expected_q.size() > 0) begin
        exp_drop = expected_q.pop_front(); 
        `uvm_info("SCB", $sformatf("Packet ID:%0h dropped correctly", exp_drop.in_id), UVM_MEDIUM)
    end
  endfunction

  //OUT_MON write and compare
  function void write_out(MyStreamTxn actual_txn);
    MyStreamTxn expected_txn;
    string table_msg;

    //for the questa simulation
    actual_trans = actual_txn;

    my_count_out++;

    if (expected_q.size() == 0) begin
      `uvm_error("SCB_ERROR", "Unexpected Output! Queue is empty.")
      return;
    end

    print_queue_content("QUEUE BEFORE COMPARISON");

    expected_txn = expected_q.pop_front();

    if (!compare_transactions(expected_txn, actual_txn)) begin
      table_msg = "\n+-------+------------+------------+\n";
      table_msg = {table_msg, "| PARAM |   [EXP]    |   [ACT]    |\n"};
      table_msg = {table_msg, "+-------+------------+------------+\n"};
      table_msg = {
        table_msg,
        $sformatf("| ID    |    %04h    |    %04h    |\n", expected_txn.in_id, actual_txn.in_id)
      };
      table_msg = {
        table_msg,
        $sformatf(
            "| OPC   |    %04h    |    %04h    |\n", expected_txn.in_opcode, actual_txn.in_opcode
        )
      };
      table_msg = {
        table_msg,
        $sformatf(
            "| PAY   |    %04h    |    %04h    |\n", expected_txn.in_payload, actual_txn.in_payload
        )
      };
      table_msg = {table_msg, "+-------+------------+------------+"};

      `uvm_error("SCB_MISMATCH", $sformatf("Mismatch Detected! Current Mode: %0d %s",
                                           reg_model.mode_reg.MODE_VAL.get_mirrored_value(),
                                           table_msg))

      packets_mismatched++;
    end else begin
      `uvm_info("SCB_MATCH", "Packet Match Successfully!", UVM_LOW)
      packets_matched++;
    end
  endfunction

  //Compare func
  function bit compare_transactions(MyStreamTxn exp, MyStreamTxn act);
    if (exp.in_id !== act.in_id) begin
      `uvm_error("SCB_COMP", $sformatf(
                 "ID Mismatch! Expected: %0h, Actual: %0h", exp.in_id, act.in_id));
      return 0;
    end
    if (exp.in_payload !== act.in_payload) return 0;
    if (exp.in_opcode !== act.in_opcode) return 0;
    return 1;
  endfunction

  //Check phase 
  function void check_phase(uvm_phase phase);

    uvm_status_e status;
    uvm_reg_data_t dut_val_in, dut_val_out, dut_val_drop;

    if (reg_model == null) begin
      `uvm_fatal("SCB", "Reg Model is null in check_phase!")
    end

    `uvm_info("SCB_CHECK", "Starting Counter Verification...", UVM_LOW)


    //REG mirroring
    dut_val_in   = reg_model.count_in_reg.get_mirrored_value();
    dut_val_out  = reg_model.count_out_reg.get_mirrored_value();
    dut_val_drop = reg_model.dropped_count_reg.get_mirrored_value();

    //Compering with our counters
    if (my_count_in !== dut_val_in)
      `uvm_error("SCB_CNT", $sformatf("Count In Mismatch! SB=%0d, DUT=%0d", my_count_in, dut_val_in
                 ))

    if (my_count_out !== dut_val_out)
      `uvm_error("SCB_CNT", $sformatf(
                 "Count Out Mismatch! SB=%0d, DUT=%0d", my_count_out, dut_val_out))

    if (my_dropped !== dut_val_drop)
      `uvm_error("SCB_CNT", $sformatf("Dropped Mismatch! SB=%0d, DUT=%0d", my_dropped, dut_val_drop
                 ))

    //Checking IN = OUT + DROP;
    if ((dut_val_out + dut_val_drop) != dut_val_in) begin
      `uvm_error("SCB_CNT", $sformatf("Invariant Violation! Out(%0d) + Drop(%0d) != In(%0d)",
                                      dut_val_out, dut_val_drop, dut_val_in))
    end

    //Checking the queue is empty
    if (expected_q.size() > 0) begin
      `uvm_error("SCB_LEFTOVER", $sformatf("Test ended with %0d packets pending!",
                                           expected_q.size()))
      print_queue_content("Leftover Packets in Queue");
    end

    `uvm_info(
        "SCB_CNT", $sformatf(
        "SCB DUT Verified! Out(%0d) + Drop(%0d) == In(%0d)", dut_val_out, dut_val_drop, dut_val_in),
        UVM_LOW)

  endfunction
endclass
