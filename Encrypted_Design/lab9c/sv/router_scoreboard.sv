// In lab09a/tb/router_scoreboard.sv

`ifndef ROUTER_SCOREBOARD_SV
`define ROUTER_SCOREBOARD_SV
class router_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(router_scoreboard)

  // Declare the "inboxes" (analysis implementation ports) for each UVC monitor
  `uvm_analysis_imp_decl(_yapp)
  `uvm_analysis_imp_decl(_chan0)
  `uvm_analysis_imp_decl(_chan1)
  `uvm_analysis_imp_decl(_chan2)

  uvm_analysis_imp_yapp #(yapp_packet, router_scoreboard) yapp_imp;
  uvm_analysis_imp_chan0 #(yapp_packet, router_scoreboard) chan0_imp;
  uvm_analysis_imp_chan1 #(yapp_packet, router_scoreboard) chan1_imp;
  uvm_analysis_imp_chan2 #(yapp_packet, router_scoreboard) chan2_imp;

  // Queues to store expected packets, indexed by address
  yapp_packet yapp_q[int][$];

  // Counters for reporting
  int packets_matched = 0;
  int packets_failed = 0;

  function new(string name = "router_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    // Construct the implementation ports
    yapp_imp  = new("yapp_imp", this);
    chan0_imp = new("chan0_imp", this);
    chan1_imp = new("chan1_imp", this);
    chan2_imp = new("chan2_imp", this);
  endfunction

  // This function is called when the YAPP monitor writes to its analysis port
  virtual function void write_yapp(yapp_packet packet);
    yapp_packet p_clone;
    $cast(p_clone, packet.clone());
    `uvm_info(get_type_name(), $sformatf("Got packet from YAPP monitor, addr=%0d", p_clone.addr),
              UVM_MEDIUM)
    // Put the expected packet into the queue for its destination address
    yapp_q[p_clone.addr].push_back(p_clone);
  endfunction

  // --- Functions for Channel 0, 1, and 2 ---
  // These are called when the Channel monitors write to their analysis ports

  virtual function void write_chan0(yapp_packet packet);
    compare_packet(packet, 0);
  endfunction

  virtual function void write_chan1(yapp_packet packet);
    compare_packet(packet, 1);
  endfunction

  virtual function void write_chan2(yapp_packet packet);
    compare_packet(packet, 2);
  endfunction

  // Generic compare function
  virtual function void compare_packet(yapp_packet received_pkt, int channel_id);
    yapp_packet expected_pkt;

    `uvm_info(get_type_name(), $sformatf("Got packet from Channel %0d monitor", channel_id),
              UVM_MEDIUM)

    if (yapp_q[channel_id].size() == 0) begin
      `uvm_error(get_type_name(), $sformatf("Channel %0d received a packet but none was expected!",
                                            channel_id))
      packets_failed++;
      return;
    end

    expected_pkt = yapp_q[channel_id].pop_front();

    if (received_pkt.compare(expected_pkt)) begin
      `uvm_info(get_type_name(), $sformatf("PACKET MATCH on Channel %0d!", channel_id), UVM_LOW)
      packets_matched++;
    end else begin
      `uvm_error(get_type_name(), $sformatf("PACKET MISMATCH on Channel %0d!", channel_id))
      `uvm_info(get_type_name(), {
                "Expected:\n", expected_pkt.sprint(), "\nReceived:\n", received_pkt.sprint()},
                UVM_NONE)
      packets_failed++;
    end
  endfunction

  // Print a summary at the end of the test
  function void report_phase(uvm_phase phase);
    `uvm_info(get_type_name(), $sformatf("--- Scoreboard Report ---"), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Packets Matched: %0d", packets_matched), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Packets Failed:  %0d", packets_failed), UVM_LOW)
    // Check if any queues are not empty, meaning packets were sent but not received
    foreach (yapp_q[i]) begin
      if (yapp_q[i].size() > 0) begin
        `uvm_error(get_type_name(),
                   $sformatf("%0d packets were expected but not received on Channel %0d",
                             yapp_q[i].size(), i))
      end
    end
    `uvm_info(get_type_name(), $sformatf("-------------------------"), UVM_LOW)
  endfunction

endclass
`endif
