`ifndef AM2940_DRIVER_SV
`define AM2940_DRIVER_SV

class am2940_driver extends am2940_base_unit;

  virtual am2940_interface.DRV intf;
  am2940_packet_channel in_chan;
  am2940_packet_channel out_chan;
  
  // New features for enhanced testing
  bit enable_random_delays = 0;
  bit enable_backpressure = 0;
  int min_delay = 1;
  int max_delay = 10;
  int backpressure_probability = 20; // Percentage

  function new(am2940_packet_channel in_chan,
               virtual am2940_interface.DRV intf,
               am2940_packet_channel out_chan,
               string name = "AM2940_DRIVER",
               int id = 0);
    super.new(name, id);
    this.in_chan = in_chan;
    this.intf = intf;
    this.out_chan = out_chan;
    this.intf.drv_cb.instr <= 3'b000;
    this.intf.drv_cb.datain <= 8'h00;
    this.intf.drv_cb.cina <= 1'b0;
    this.intf.drv_cb.cinw <= 1'b0;
  endfunction: new

  task run();
    super.run();
    drive_packets();
  endtask: run

  task drive_packets();
    am2940_packet pkt;
    $display("[%0t] %s: Starting to drive packets", $time, name);
    $display("[%0t] %s: Random delays: %s, Backpressure: %s", 
             $time, name, 
             enable_random_delays ? "ENABLED" : "DISABLED",
             enable_backpressure ? "ENABLED" : "DISABLED");

    forever begin
      in_chan.get(pkt);
      
      // Apply backpressure if enabled
      if (enable_backpressure && ($urandom_range(1,100) <= backpressure_probability)) begin
        int backpressure_cycles = $urandom_range(3, 10);
        $display("[%0t] %s: Applying backpressure for %0d cycles", 
                 $time, name, backpressure_cycles);
        repeat(backpressure_cycles) @(intf.drv_cb);
      end
      
      drive_packet(pkt);
      pkt.print("DRV");
      
      if (out_chan != null) begin
        out_chan.put(pkt.copy());
      end
      
      // Apply random delay between packets if enabled
      if (enable_random_delays) begin
        int delay_cycles = $urandom_range(min_delay, max_delay);
        if (delay_cycles > 0) begin
          $display("[%0t] %s: Random delay: %0d cycles", $time, name, delay_cycles);
          repeat(delay_cycles) @(intf.drv_cb);
        end
      end
    end
  endtask: drive_packets

  task drive_packet(am2940_packet pkt);
    // Pre-drive delay if random delays enabled
    if (enable_random_delays) begin
      int pre_delay = $urandom_range(0, max_delay/2);
      if (pre_delay > 0) repeat(pre_delay) @(intf.drv_cb);
    end
    
    repeat (2) @(intf.drv_cb);
    intf.drv_cb.instr <= pkt.instr;
    intf.drv_cb.datain <= pkt.datain;
    
    repeat (2) @(intf.drv_cb);
    intf.drv_cb.datain <= 8'h00;
    intf.drv_cb.instr <= 3'b000;
    
    repeat (1) @(intf.drv_cb);
  endtask: drive_packet

endclass: am2940_driver
`endif