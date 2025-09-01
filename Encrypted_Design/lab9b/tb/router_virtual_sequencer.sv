// In lab08/tb/router_virtual_sequencer.sv
import uvm_pkg::*;
`include "uvm_macros.svh"
class router_virtual_sequencer extends uvm_sequencer;
  `uvm_component_utils(router_virtual_sequencer)

  // Handles to the "real" sequencers that this virtual sequencer will control [cite: 829]
  yapp_pkg::yapp_tx_sequencer yapp_seqr;
  hbus_pkg::hbus_master_sequencer hbus_seqr;

  function new(string name = "router_virtual_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

endclass
