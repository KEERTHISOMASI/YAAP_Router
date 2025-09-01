

class router_tb extends uvm_component;
  `uvm_component_utils(router_tb)
  // Fully qualified environment types
  yapp_pkg::yapp_env env;

  channel_pkg::channel_env channel_env0;
  channel_pkg::channel_env channel_env1;
  channel_pkg::channel_env channel_env2;

  hbus_pkg::hbus_env hbus;

  router_virtual_sequencer v_seqr;
  router_scoreboard scoreboard;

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
    scoreboard = router_scoreboard::type_id::create("scoreboard", this);

    hbus = hbus_pkg::hbus_env::type_id::create("hbus", this);
    v_seqr = router_virtual_sequencer::type_id::create("v_seqr", this);
  endfunction : build_phase
  // New: connect_phase to link the sequencers
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // Point the virtual sequencer's handles to the actual sequencers
    v_seqr.hbus_seqr = hbus.masters[0].sequencer;
    v_seqr.yapp_seqr = env.agent.sequencer;
    env.agent.monitor.tx_item_collected_port.connect(scoreboard.yapp_imp);
    channel_env0.monitor.item_collected_port.connect(scoreboard.chan0_imp);
    channel_env1.monitor.item_collected_port.connect(scoreboard.chan1_imp);
    channel_env2.monitor.item_collected_port.connect(scoreboard.chan2_imp);
  endfunction
endclass : router_tb

