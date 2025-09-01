// In lab09b/sv/router_module_env.sv
/*
class router_module_env extends uvm_env;
  `uvm_component_utils(router_module_env)
THIS_IS_A_DELIBERATE_ERROR;
  // Handles for the internal components
  router_reference  reference;
  router_scoreboard scoreboard;

  // Analysis imps to receive data from the UVCs
  `uvm_analysis_imp_decl(_yapp)
  `uvm_analysis_imp_decl(_hbus)
  `uvm_analysis_imp_decl(_chan0)
  `uvm_analysis_imp_decl(_chan1)
  `uvm_analysis_imp_decl(_chan2)

  uvm_analysis_imp_yapp #(yapp_packet, router_module_env) yapp_imp;
  uvm_analysis_imp_hbus #(hbus_transaction, router_module_env) hbus_imp;
  uvm_analysis_imp_chan0 #(yapp_packet, router_module_env) chan0_imp;
  uvm_analysis_imp_chan1 #(yapp_packet, router_module_env) chan1_imp;
  uvm_analysis_imp_chan2 #(yapp_packet, router_module_env) chan2_imp;

  function new(string name = "router_module_env", uvm_component parent = null);
    super.new(name, parent);
    yapp_imp  = new("yapp_imp", this);
    hbus_imp  = new("hbus_imp", this);
    chan0_imp = new("chan0_imp", this);
    chan1_imp = new("chan1_imp", this);
    chan2_imp = new("chan2_imp", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    reference  = router_reference::type_id::create("reference", this);
    scoreboard = router_scoreboard::type_id::create("scoreboard", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    /*   // Connect external imps to internal components
    this.yapp_imp.connect(reference.yapp_imp);
    this.hbus_imp.connect(reference.hbus_imp);
    this.chan0_imp.connect(scoreboard.chan0_imp);
    this.chan1_imp.connect(scoreboard.chan1_imp);
    this.chan2_imp.connect(scoreboard.chan2_imp);

    // Connect the reference model's output to the scoreboard's input
    reference.yapp_valid_port.connect(scoreboard.yapp_imp);
  endfunction
endclass*/

// In lab09b/sv/router_module_env.sv
import yapp_pkg::*;
import hbus_pkg::*;

class router_module_env extends uvm_env;
  `uvm_component_utils(router_module_env)

  // Handles for the internal components
  router_reference                        reference;
  router_scoreboard                       scoreboard;

  // Analysis imps to receive data from the UVCs
  uvm_analysis_export #(yapp_packet)      yapp_export;
  uvm_analysis_export #(hbus_transaction) hbus_export;
  uvm_analysis_export #(yapp_packet)      chan0_export;
  uvm_analysis_export #(yapp_packet)      chan1_export;
  uvm_analysis_export #(yapp_packet)      chan2_export;
  function new(string name = "router_module_env", uvm_component parent = null);
    super.new(name, parent);
    yapp_export  = new("yapp_export", this);
    hbus_export  = new("hbus_export", this);
    chan0_export = new("chan0_export", this);
    chan1_export = new("chan1_export", this);
    chan2_export = new("chan2_export", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    reference  = router_reference::type_id::create("reference", this);
    scoreboard = router_scoreboard::type_id::create("scoreboard", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    this.yapp_export.connect(reference.yapp_imp);
    this.hbus_export.connect(reference.hbus_imp);
    this.chan0_export.connect(scoreboard.chan0_imp);
    this.chan1_export.connect(scoreboard.chan1_imp);
    this.chan2_export.connect(scoreboard.chan2_imp);
    // Connect the reference model's output to the scoreboard's input
    reference.yapp_valid_port.connect(scoreboard.yapp_imp);
  endfunction
  /*
  // --- These 5 functions MUST be present ---

  virtual function void write_yapp(yapp_packet packet);
    reference.yapp_imp.write(packet);
  endfunction

  virtual function void write_hbus(hbus_transaction trans);
    reference.hbus_imp.write(trans);
  endfunction

  virtual function void write_chan0(yapp_packet packet);
    scoreboard.chan0_imp.write(packet);
  endfunction

  virtual function void write_chan1(yapp_packet packet);
    scoreboard.chan1_imp.write(packet);
  endfunction

  virtual function void write_chan2(yapp_packet packet);
    scoreboard.chan2_imp.write(packet);
  endfunction
*/
endclass
