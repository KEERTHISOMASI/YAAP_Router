// In lab08/tb/router_vtest_lib.sv
class base_test extends uvm_test;
  `uvm_component_utils(base_test)

  router_tb route;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    route = router_tb::type_id::create("route", this);
  endfunction : build_phase

  virtual function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction : end_of_elaboration_phase

  virtual function void check_phase(uvm_phase phase);
    check_config_usage();
  endfunction : check_phase


endclass : base_test


class simple_test extends base_test;
  `uvm_component_utils(simple_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);



    // YAPP UVC default sequence
    uvm_config_wrapper::set(this, "route.env.agent.sequencer.run_phase", "default_sequence",
                            yapp_pkg::yapp_012_seq::type_id::get());

    // Channel UVC default sequences
    uvm_config_wrapper::set(this, "route.channel_env0.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env1.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env2.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    set_type_override_by_type(yapp_packet::get_type(), short_yapp_packet::get_type());

    // uvm_factory::get().print();



  endfunction

endclass : simple_test

//------------------------------------------------------------------------------
// test_uvc_integration
// Purpose: Demonstrates integration of HBUS + YAPP UVCs
//   - HBUS UVC programs router (MAXPKTSIZE=20, enable=1)
//   - YAPP UVC runs the all-channel sequence (1..22 payloads, 20% bad parity)
//------------------------------------------------------------------------------
class test_uvc_integration extends base_test;
  `uvm_component_utils(test_uvc_integration)

  function new(string name = "test_uvc_integration", uvm_component parent);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);


    // Channel UVC default sequences (for responses)
    uvm_config_wrapper::set(this, "route.channel_env0.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env1.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env2.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    // HBUS first (program router)
    uvm_config_wrapper::set(this, "route.hbus.masters[0].sequencer.run_phase", "default_sequence",
                            hbus_pkg::hbus_small_packet_seq::type_id::get());

    // THEN YAPP stimulus
    uvm_config_wrapper::set(this, "route.env.agent.sequencer.run_phase", "default_sequence",
                            yapp_all_ch_incr_payload_seq::type_id::get());

  endfunction : build_phase

endclass : test_uvc_integration

class virtual_seq_test extends base_test;
  `uvm_component_utils(virtual_seq_test)

  function new(string name = "virtual_seq_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    // We do NOT call super.build_phase() because the base_test sets a 
    // default_sequence on the YAPP sequencer, which we don't want.
    super.build_phase(phase);
    // 1. Set the default sequence on our NEW virtual sequencer [cite: 855]
    set_type_override_by_type(yapp_packet::get_type(),
                              short_yapp_packet::get_type());    // 2. We still need to tell the channel UVCs to be ready to receive [cite: 854]
    uvm_config_wrapper::set(this, "route.channel_env0.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env1.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env2.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());


    uvm_config_wrapper::set(this, "route.vseqr.run_phase", "default_sequence",
                            router_simple_vseq::type_id::get());

  endfunction
  virtual task run_phase(uvm_phase phase);
    router_simple_vseq vseq;
    phase.raise_objection(this, "Starting router_simple_vseq");

    vseq = router_simple_vseq::type_id::create("vseq");
    // We start the sequence on the virtual sequencer which is inside our 'route' handle
    vseq.start(route.v_seqr);
    #10000ns;
    phase.drop_objection(this, "Finished router_simple_vseq");
  endtask
endclass

// Add this to router_vtest_lib.sv

class dropped_packet_test extends base_test;
  `uvm_component_utils(dropped_packet_test)

  function new(string name = "dropped_packet_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  virtual function void build_phase(uvm_phase phase);
    // We do NOT call super.build_phase() because the base_test sets a 
    // default_sequence on the YAPP sequencer, which we don't want.
    super.build_phase(phase);
    // 1. Set the default sequence on our NEW virtual sequencer [cite: 855]
    set_type_override_by_type(yapp_packet::get_type(),
                              short_yapp_packet::get_type());    // 2. We still need to tell the channel UVCs to be ready to receive [cite: 854]
    uvm_config_wrapper::set(this, "route.channel_env0.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env1.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env2.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());


    uvm_config_wrapper::set(this, "route.vseqr.run_phase", "default_sequence",
                            dropped_packet_vseq::type_id::get());

  endfunction

  // This test is almost identical to virtual_seq_test, but starts our new sequence
  virtual task run_phase(uvm_phase phase);
    dropped_packet_vseq vseq;
    vseq = dropped_packet_vseq::type_id::create("vseq");
    phase.raise_objection(this, "Starting dropped_packet_vseq");
    vseq.start(route.v_seqr);  // Note: path to v_seqr is inside router_uvc now
    #10000ns phase.drop_objection(this, "Finished dropped_packet_vseq");
  endtask
endclass

// Add this to router_vtest_lib.sv





class disable_while_sending_test extends base_test;
  `uvm_component_utils(disable_while_sending_test)

  function new(string name = "disable_while_sending_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  virtual function void build_phase(uvm_phase phase);
    // We do NOT call super.build_phase() because the base_test sets a 
    // default_sequence on the YAPP sequencer, which we don't want.
    super.build_phase(phase);
    // 1. Set the default sequence on our NEW virtual sequencer [cite: 855]
    //set_type_override_by_type(yapp_packet::get_type(),
    //                        short_yapp_packet::get_type());    // 2. We still need to tell the channel UVCs to be ready to receive [cite: 854]
    uvm_config_wrapper::set(this, "route.channel_env0.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env1.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env2.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());


    uvm_config_wrapper::set(this, "route.vseqr.run_phase", "default_sequence",
                            disable_while_sending_vseq::type_id::get());

  endfunction
  virtual task run_phase(uvm_phase phase);
    disable_while_sending_vseq vseq = disable_while_sending_vseq::type_id::create("vseq");

    phase.raise_objection(this, "Starting disable_while_sending_vseq");
    vseq.start(route.v_seqr);
    // Add a final delay to allow the last packets to drain from the DUT
    #20000ns;
    phase.drop_objection(this, "Finished disable_while_sending_vseq");
  endtask
endclass







class directed_seq_api_test extends base_test;
  `uvm_component_utils(directed_seq_api_test)

  function new(string name = "directed_seq_api_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase is still needed for the channel receivers
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_config_wrapper::set(this, "route.channel_env0.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env1.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());

    uvm_config_wrapper::set(this, "route.channel_env2.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_pkg::channel_rx_resp_seq::type_id::get());


    uvm_config_wrapper::set(this, "route.vseqr.run_phase", "default_sequence",
                            hif_api_seq::type_id::get());

  endfunction

  virtual task run_phase(uvm_phase phase);
    bit [7:0] read_data;
    // 1. Create an instance of our API sequence
    hif_api_seq api_seq;
    phase.raise_objection(this, "yes");

    api_seq = hif_api_seq::type_id::create("api_seq");
    api_seq.start(route.hbus.masters[0].sequencer);
    // 2. Manually set the sequencer handle inside the API sequence object
    //api_seq.v_seqr = route.v_seqr;

    // 3. Now you can call the API tasks on the sequence object
    api_seq.write_hif(0, 15);
    api_seq.read_hif(0, read_data);
    #100ns;
    api_seq.write_hif(1, 0);
    api_seq.read_hif(1, read_data);

    `uvm_info(get_type_name(), "--- Directed Sequence-API Test Finished ---", UVM_LOW)
    phase.drop_objection(this, "no");
  endtask
endclass







