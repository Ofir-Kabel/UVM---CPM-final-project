class SeqStressOut extends SeqOut; // יורש מה-Base
  `uvm_object_utils(SeqStressOut)

  function new(string name = "SeqStressOut");
    super.new(name);
  endfunction

  // Overriding the randomization function to add stress conditions
  virtual function bit randomize_req(MyStreamTxn req);

    // For stress testing, we can bias delay_cycles towards lower values
    return req.randomize() with { 
        delay_cycles dist { 0 := 10, [1:10] := 90 }; 
    };
  endfunction

endclass