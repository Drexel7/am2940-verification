`ifndef AM2940_MONITOR_SV
`define AM2940_MONITOR_SV

class am2940_monitor extends am2940_base_unit;

  virtual am2940_interface.MON intf;
  am2940_packet_channel out_chan;
  
  bit enable_random_delays = 0;
  int min_delay = 1;
  int max_delay = 5;

  function new(virtual am2940_interface.MON intf,
               am2940_packet_channel out_chan,
               string name = "AM2940_MONITOR",
               int id = 0);
    super.new(name, id);
    this.intf = intf;
    this.out_chan = out_chan;
  endfunction: new

  task run();
    super.run();
    monitor_transactions();
  endtask: run

  task monitor_transactions();
    $display("[%0t] %s: Starting to monitor transactions", $time, name);
    $display("[%0t] %s: Random delays: %s", $time, name, 
             enable_random_delays ? "ENABLED" : "DISABLED");

    forever begin
      am2940_packet pkt = new();

      wait_for_transaction_start();

      pkt.instr   = intf.mon_cb.instr;
      pkt.datain  = intf.mon_cb.datain;

      // Apply random delay if enabled
      if (enable_random_delays) begin
        int monitor_delay = $urandom_range(min_delay, max_delay);
        if (monitor_delay > 0) begin
          $display("[%0t] %s: Random monitor delay: %0d cycles", 
                   $time, name, monitor_delay);
          repeat(monitor_delay) @(intf.mon_cb);
        end
      end

      $display("DATA_IN_MONITOR:: time=%0t id=%10d, outaddr=0x0, data=0x%0h, a=0, w=0, instr_name=%s, instr = %0d (%03b)",
               $time, pkt.id, pkt.datain, get_instr_name(pkt.instr), pkt.instr, pkt.instr);

      monitor_transaction_completion(pkt);

      pkt.print("MON");
      out_chan.put(pkt);
      
      if (enable_random_delays) begin
        int post_delay = $urandom_range(0, max_delay/2);
        if (post_delay > 0) repeat(post_delay) @(intf.mon_cb);
      end
    end
  endtask: monitor_transactions

  task wait_for_transaction_start();
    forever begin
      @(intf.mon_cb);
      if (intf.mon_cb.instr != 0) begin
        $display("[%0t] %s: Detected transaction start, instr=%0b", 
                 $time, name, intf.mon_cb.instr);
        return;
      end
    end
  endtask: wait_for_transaction_start

  task monitor_transaction_completion(am2940_packet pkt);
    int cycle_count = 0;
    bit found_meaningful_outputs = 1'b0;

    repeat(5) begin 
      @(intf.mon_cb);
      cycle_count++;

      if (intf.mon_cb.instr != 0) begin
        pkt.expected_address = intf.mon_cb.address;
        pkt.expected_dataout = intf.mon_cb.dataout;
        pkt.expected_oedata  = intf.mon_cb.oedata;
        pkt.expected_cona    = intf.mon_cb.cona;
        pkt.expected_conw    = intf.mon_cb.conw;
        pkt.expected_done    = intf.mon_cb.done;
        found_meaningful_outputs = 1'b1;

        // Afișare monitor OUT
        $display("OUT_MONITOR     : time=%0t id=%10d, outaddr=0x%0h, data=0x%0h, a=%0b, w=%0b, instr_name=%s, instr = %0d (%03b)",
                 $time, pkt.id, pkt.expected_address, pkt.expected_dataout,
                 pkt.expected_cona, pkt.expected_conw,
                 get_instr_name(pkt.instr), pkt.instr, pkt.instr);
      end

      if (intf.mon_cb.instr == 0 && cycle_count > 1) begin
        break;
      end
    end

    if (!found_meaningful_outputs) begin
      $display("[%0t] %s: WARNING - No outputs sampled during active instruction", $time, name);
    end
  endtask: monitor_transaction_completion

  task wait_for_transaction_end();
    forever begin
      @(intf.mon_cb);
      if (intf.mon_cb.instr == 3'b000) begin
        $display("[%0t] %s: Transaction ended (instr=000)", $time, name);
        return;
      end
    end
  endtask: wait_for_transaction_end

  function string get_instr_name(bit [2:0] instr);
    case(instr)
      3'b000: return "NOP";
      3'b001: return "READ";
      3'b010: return "WRITE";
      3'b011: return "EXECUTE";
      3'b100: return "RESET";
      3'b101: return "STATUS";
      3'b110: return "CONFIG";
      3'b111: return "DEBUG";
      default: return "UNKNOWN";
    endcase
  endfunction: get_instr_name

endclass: am2940_monitor

`endif