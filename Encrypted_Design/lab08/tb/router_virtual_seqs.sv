import uvm_pkg::*;

// include the UVM macros
`include "uvm_macros.svh"


class router_simple_vseq extends uvm_sequence;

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
    `uvm_info(get_type_name(),
              "DEBUG://////////////////////////////////////// Virtual sequence CONSTRUCTOR called.//////////////////////////////////////////////",
              UVM_LOW)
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
