// In lab09b/sv/router_reference.sv

class router_reference extends uvm_component;
  `uvm_component_utils(router_reference)

  // Inboxes for YAPP and HBUS traffic
  `uvm_analysis_imp_decl(_yapp)
  `uvm_analysis_imp_decl(_hbus)
  uvm_analysis_imp_yapp #(yapp_packet, router_reference) yapp_imp;
  uvm_analysis_imp_hbus #(hbus_transaction, router_reference) hbus_imp;

  // Broadcast port for sending VALID packets to the scoreboard
  uvm_analysis_port #(yapp_packet) yapp_valid_port;

  // Local copies of the DUT's registers
  protected int max_pkt_size_reg = 63;  // Default reset value
  protected bit router_en_reg = 1;  // Default reset value

  // Counters for dropped packets
  protected int dropped_by_size = 0;
  protected int dropped_by_addr = 0;
  protected int dropped_by_en = 0;
  protected int dropped = 0;

  function new(string name = "router_reference", uvm_component parent = null);
    super.new(name, parent);
    yapp_imp = new("yapp_imp", this);
    hbus_imp = new("hbus_imp", this);
    yapp_valid_port = new("yapp_valid_port", this);
  endfunction

  // Called when the HBUS monitor sees a transaction
  virtual function void write_hbus(hbus_transaction trans);
    if (trans.hwr_rd == hbus_pkg::HBUS_WRITE) begin
      hbus_transaction packet;

      `uvm_info(get_type_name(), $sformatf(
                "HBUS WRITE detected, updating local registers. ADDR=%0d DATA=%0h",
                trans.haddr,
                trans.hdata
                ), UVM_MEDIUM);
      $cast(packet, trans.clone());
      if (packet.haddr == 0) max_pkt_size_reg = packet.hdata;
      if (packet.haddr == 1) router_en_reg = packet.hdata;
    end
  endfunction

  // Called when the YAPP monitor sees a packet
  virtual function void write_yapp(yapp_packet packet1);
    bit is_valid = 1;
    yapp_packet packet;
    $cast(packet, packet1.clone());
    if (!router_en_reg) begin
      `uvm_info(get_type_name(), "Packet DROPPED (Router Disabled)", UVM_MEDIUM);
      dropped_by_en++;
      dropped++;
      is_valid = 0;
    end else if (packet.addr == 3) begin
      `uvm_info(get_type_name(), "Packet DROPPED (Illegal Address 3)", UVM_MEDIUM);
      dropped_by_addr++;
      dropped++;
      is_valid = 0;
    end else if (packet.length > max_pkt_size_reg) begin
      `uvm_info(get_type_name(), $sformatf(
                "Packet DROPPED (Length %0d > MAXPKTSIZE %0d)", packet.length, max_pkt_size_reg),
                UVM_MEDIUM);
      dropped_by_size++;
      dropped++;
      is_valid = 0;
    end

    // If the packet is valid, forward it to the scoreboard
    if (is_valid) begin
      `uvm_info(get_type_name(), "Packet is VALID, forwarding to scoreboard", UVM_MEDIUM)
      yapp_valid_port.write(packet);
    end
  endfunction

  // You can add a report_phase here to print the dropped packet counts
endclass
