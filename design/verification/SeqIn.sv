// Class: SeqIn
// Description: Generates random packets to drive the DUT interface.
class SeqIn extends uvm_sequence #(MyStreamTxn);
  `uvm_object_utils(SeqIn)

  // Knob to control how many packets to send
  MyStreamTxn pkt;
  rand int num_packets;
  rand bit stress_enable;
  rand int delay_cycles;

  // Constraint: default to a reasonable number
  constraint num_packets_c {soft num_packets inside {[5 : 10]};}
  constraint stress_c {
    if (stress_enable)
    {delay_cycles == 0;}
    else
    {delay_cycles inside {[3 : 5]};}
  }

  function new(string name = "SeqIn");
    super.new(name);
  endfunction

  // //now we can control the randomization of the packet here if needed
  // virtual function bit randomize_pkt(MyStreamTxn pkt);
  //   return pkt.randomize();
  // endfunction

  virtual task body();

    for (int i = 0; i < num_packets; i++) begin
      pkt = MyStreamTxn::type_id::create("pkt");

      start_item(pkt);

      //randomize the packet
      if (!pkt.randomize()) begin
        `uvm_error("SEQ_IN", "Packet randomization failed")
      end

      pkt.delay_cycles = delay_cycles;

      finish_item(pkt);
    end
  endtask
endclass
