  class SeqInDrop extends SeqIn;
  `uvm_object_utils(SeqInDrop)

  rand bit [3:0] drop_opcode; 

  function new(string name = "SeqInDrop");
    super.new(name);
  endfunction

  virtual task body();

    for (int i = 0; i < num_packets; i++) begin
      pkt = MyStreamTxn::type_id::create("pkt");

      start_item(pkt);

      //randomize the packet
      if (!pkt.randomize()) begin
        `uvm_error("SEQ_IN", "Packet randomization failed")
      end
      pkt.in_opcode = drop_opcode;
      pkt.delay_cycles = delay_cycles;

      finish_item(pkt);
    end
  endtask

endclass