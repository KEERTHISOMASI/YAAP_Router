import uvm_pkg::*;

// include the UVM macros
`include "uvm_macros.svh"


class router_simple_vseq extends uvm_sequence #(yapp_packet);

  `uvm_object_utils(router_simple_vseq)
  `uvm_declare_p_sequencer(router_virtual_sequencer)

  // YAPP packets sequences
  yapp_pkg::six_yapp_seq              six_yapp;
  yapp_pkg::yapp_012_seq              yapp_012;

  // HBUS sequences
  hbus_pkg::hbus_small_packet_seq     hbus_small_pkt_seq;
  hbus_pkg::hbus_read_max_pkt_seq     hbus_rd_seq;
  hbus_pkg::hbus_set_default_regs_seq hbus_large_pkt_seq;


  function new(string name = "router_simple_vseq");
    super.new(name);
  endfunction : new

  virtual task body();
    `uvm_info(get_type_name(), "Virtual sequence BODY has started!", UVM_LOW)
    // All your `uvm_do_on` calls go here...
    `uvm_do_on(hbus_small_pkt_seq, p_sequencer.hbus_seqr)
    `uvm_do_on(hbus_rd_seq, p_sequencer.hbus_seqr)
    `uvm_do_on(yapp_012, p_sequencer.yapp_seqr)
    `uvm_do_on(yapp_012, p_sequencer.yapp_seqr)
    `uvm_do_on(hbus_large_pkt_seq, p_sequencer.hbus_seqr)
    `uvm_do_on(hbus_rd_seq, p_sequencer.hbus_seqr)
    `uvm_do_on(six_yapp, p_sequencer.yapp_seqr)
  endtask : body



endclass : router_simple_vseq

// Add this to router_virtual_seqs.sv

class dropped_packet_vseq extends uvm_sequence #(yapp_packet);
  `uvm_object_utils(dropped_packet_vseq)
  `uvm_declare_p_sequencer(router_virtual_sequencer)

  function new(string name = "dropped_packet_vseq");
    super.new(name);
  endfunction

  virtual task body();
    hbus_write_seq hbus_write = hbus_write_seq::type_id::create("hbus_write");
    yapp_packet    yapp_pkt   = yapp_packet::type_id::create("yapp_pkt");

    `uvm_info(get_type_name(), "--- Starting Dropped Packet Virtual Sequence ---", UVM_LOW)

    // 1. Configure router for a small max packet size (e.g., 10)
    `uvm_info(get_type_name(), "Setting MAXPKTSIZE = 10", UVM_LOW)
    `uvm_do_on_with(hbus_write, p_sequencer.hbus_seqr,
                    {
        address == 0; data == 10;
    })

    // 2. Send a packet that is TOO LARGE (e.g., length = 12)
    `uvm_info(get_type_name(), "Sending oversized packet (length=12)", UVM_LOW)
    `uvm_do_on_with(yapp_pkt, p_sequencer.yapp_seqr,
                    {
        length == 8;
    })
    `uvm_do_on_with(yapp_pkt, p_sequencer.yapp_seqr,
                    {
        length == 12;
    })

    // 3. Send a packet that is VALID (e.g., length = 8)
    `uvm_info(get_type_name(), "Sending valid packet (length=8)", UVM_LOW)
    `uvm_do_on_with(yapp_pkt, p_sequencer.yapp_seqr,
                    {
        length == 8;
    })

    `uvm_info(get_type_name(), "--- Virtual Sequence Finished ---", UVM_LOW)
  endtask
endclass



class disable_while_sending_vseq extends uvm_sequence;
  `uvm_object_utils(disable_while_sending_vseq)
  `uvm_declare_p_sequencer(router_virtual_sequencer)

  function new(string name = "disable_while_sending_vseq");
    super.new(name);
  endfunction

  virtual task body();
    hbus_pkg::hbus_write_seq hbus_write = hbus_write_seq::type_id::create("hbus_write");
    yapp_pkg::yapp_packet    yapp_pkt   = yapp_pkg::yapp_packet::type_id::create("yapp_pkt");
    `uvm_info(get_type_name(), "--- Starting Disable-While-Sending Sequence ---", UVM_LOW)

    `uvm_info(get_type_name(), "Starting background stream of 25 YAPP packets...", UVM_LOW);
    repeat (25) begin
      `uvm_do_on(yapp_pkt, p_sequencer.yapp_seqr);
    end
    `uvm_info(get_type_name(), "Finished background stream of YAPP packets.", UVM_LOW);
    #500ns;

    `uvm_info(get_type_name(), ">>> DISABLING DUT via HBUS <<<", UVM_LOW);
    `uvm_do_on_with(hbus_write, p_sequencer.hbus_seqr, {address == 1; data == 0;})
    repeat (25) begin
      `uvm_do_on(yapp_pkt, p_sequencer.yapp_seqr);
    end
    #5000ns;

    `uvm_info(get_type_name(), ">>> RE-ENABLING DUT via HBUS <<<", UVM_LOW);
    `uvm_do_on_with(hbus_write, p_sequencer.hbus_seqr, {address == 1; data == 1;})
    #500ns;
    repeat (25) begin
      `uvm_do_on(yapp_pkt, p_sequencer.yapp_seqr);
    end
    #5000ns;
    `uvm_info(get_type_name(), "--- Disable-While-Sending Sequence Finished ---", UVM_LOW)
  endtask
endclass


class hif_api_seq extends uvm_sequence #(hbus_transaction);

  `uvm_object_utils(hif_api_seq)
  `uvm_declare_p_sequencer(hbus_master_sequencer)

  function new(string name = "hif_api_seq");
    super.new(name);
    // This sequence should NOT handle objections itself
    //  set_automatic_phase_objection(0);
  endfunction

  hbus_transaction trans;
  // --- API Task: write_hif ---
  task write_hif(bit [7:0] addr, bit [7:0] data);
    trans = hbus_transaction::type_id::create("trans");
    `uvm_do_with(trans, { trans.haddr == addr; trans.hdata == data; trans.hwr_rd == HBUS_WRITE; })
    `uvm_info(get_type_name(), $sformatf("HIF WRITE Addr:%0h Data:%0h", addr, data), UVM_MEDIUM)
  endtask

  // --- API Task: read_hif ---
  task read_hif(bit [7:0] addr, output bit [7:0] data);
    trans = hbus_transaction::type_id::create("trans");
    `uvm_do_with(trans, { trans.haddr == addr; trans.hwr_rd == HBUS_READ; })
    data = trans.hdata;
    `uvm_info(get_type_name(), $sformatf("HIF READ Addr:%0h Data:%0h", addr, data), UVM_MEDIUM);
  endtask
endclass
