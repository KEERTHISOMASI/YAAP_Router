
class router_tb extends uvm_component;
  `uvm_component_utils(router_tb)
  // Fully qualified environment types
  yapp_pkg::yapp_env env;

  channel_pkg::channel_env channel_env0;
  channel_pkg::channel_env channel_env1;
  channel_pkg::channel_env channel_env2;

  hbus_pkg::hbus_env hbus;

  router_virtual_sequencer v_seqr;

  router_module_env router_uvc;
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    set_config_int("*", "recording_detail", 1);
    super.build_phase(phase);

    // Create environments
    env = yapp_pkg::yapp_env::type_id::create("env", this);

    set_config_int("channel_env*", "has_rx", 1);
    set_config_int("channel_env*", "has_tx", 0);

    channel_env0 = channel_pkg::channel_env::type_id::create("channel_env0", this);
    channel_env1 = channel_pkg::channel_env::type_id::create("channel_env1", this);
    channel_env2 = channel_pkg::channel_env::type_id::create("channel_env2", this);

    set_config_int("hbus", "num_masters", 1);
    set_config_int("hbus", "num_slaves", 0);
    router_uvc = router_module_env::type_id::create("router_uvc", this);

    hbus = hbus_pkg::hbus_env::type_id::create("hbus", this);
    v_seqr = router_virtual_sequencer::type_id::create("v_seqr", this);
  endfunction : build_phase
  // New: connect_phase to link the sequencers
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // Point the virtual sequencer's handles to the actual sequencers
    v_seqr.hbus_seqr = hbus.masters[0].sequencer;
    v_seqr.yapp_seqr = env.agent.sequencer;
    ////////////////////m 2 s////////////
    env.agent.monitor.item_collected_port.connect(router_uvc.yapp_export);
    hbus.masters[0].monitor.item_collected_port.connect(router_uvc.hbus_export);
    channel_env0.monitor.item_collected_port.connect(router_uvc.chan0_export);
    channel_env1.monitor.item_collected_port.connect(router_uvc.chan1_export);
    channel_env2.monitor.item_collected_port.connect(
        router_uvc.chan2_export);  // --- Reference model → scoreboard ---
    // router_uvc.reference.yapp_valid_port.connect(router_uvc.scoreboard.yapp_imp);
  endfunction
endclass : router_tb

