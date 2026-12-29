`ifndef AM2940_GENERATOR_SV
`define AM2940_GENERATOR_SV

class am2940_generator extends am2940_base_unit;

  am2940_packet_channel out_chan;
  int num_packets;
  int num_packets_generated;
  
  // New features for enhanced testing
  bit enable_corner_cases = 0;
  bit enable_burst_mode = 0;
  int corner_case_probability = 15; // Percentage
  int burst_probability = 10; // Percentage

  function new(am2940_packet_channel out_chan, int num_packets, string name = "AM2940_GENERATOR", int id = 0);
    super.new(name, id);
    this.out_chan = out_chan;
    this.num_packets = num_packets;
    this.num_packets_generated = 0;
  endfunction: new

  virtual task run();
    super.run();
    generate_packets();
  endtask: run

  task generate_packets();
    am2940_packet pkt; 
    $display("[%0t] %s: Starting packet generation", $time, name);
    $display("[%0t] %s: Corner cases: %s, Burst mode: %s", 
             $time, name,
             enable_corner_cases ? "ENABLED" : "DISABLED",
             enable_burst_mode ? "ENABLED" : "DISABLED");
    
    repeat(num_packets) begin
      // Check if we should generate a burst
      if (enable_burst_mode && ($urandom_range(1,100) <= burst_probability)) begin
        generate_burst();
      end else begin
        pkt = new();
        
        // Apply corner case generation if enabled
        if (enable_corner_cases && ($urandom_range(1,100) <= corner_case_probability)) begin
          generate_corner_case_packet(pkt);
        end else begin
          if (!pkt.randomize()) begin
            $fatal(1, "[%0t] %s: Randomization failed", $time, name);
          end
        end
        
        calculate_expected_outputs(pkt);
        pkt.print("GEN");
        $display("[%0t] %s: Putting packet %0d into channel", $time, name, pkt.id);
        out_chan.put(pkt);
        num_packets_generated++;
        #10;
      end
    end
    
    $display("[%0t] %s: All packets generated (%0d total)", $time, name, num_packets_generated);
  endtask: generate_packets

  task generate_burst();
    int burst_size = $urandom_range(2, 5);
    am2940_packet pkt;
    
    $display("[%0t] %s: Generating burst of %0d packets", $time, name, burst_size);
    
    repeat(burst_size) begin
      if (num_packets_generated >= num_packets) break;
      
      pkt = new();
      if (!pkt.randomize()) begin
        $fatal(1, "[%0t] %s: Burst randomization failed", $time, name);
      end
      
      calculate_expected_outputs(pkt);
      pkt.print("GEN_BURST");
      out_chan.put(pkt);
      num_packets_generated++;
      #2; // Shorter delay for burst mode
    end
  endtask: generate_burst

  task generate_corner_case_packet(am2940_packet pkt);
    int corner_type = $urandom_range(1, 4);
    
    case(corner_type)
      1: begin // All zeros
        pkt.instr = 3'b000;
        pkt.datain = 8'h00;
        $display("[%0t] %s: Generated corner case - all zeros", $time, name);
      end
      2: begin // All ones data with random instruction
        if (!pkt.randomize() with {datain == 8'hFF;}) begin
          $fatal(1, "[%0t] %s: Corner case randomization failed", $time, name);
        end
        $display("[%0t] %s: Generated corner case - all ones data", $time, name);
      end
      3: begin // Specific rare instructions
        pkt.instr = (($urandom_range(1,2) == 1) ? 3'b110 : 3'b111); // CONFIG or DEBUG
        if (!pkt.randomize() with {instr == local::pkt.instr;}) begin
          $fatal(1, "[%0t] %s: Rare instruction randomization failed", $time, name);
        end
        $display("[%0t] %s: Generated corner case - rare instruction %s", 
                 $time, name, get_instr_name(pkt.instr));
      end
      4: begin // Sequential pattern
        static bit [7:0] seq_data = 8'h01;
        pkt.datain = seq_data;
        seq_data = seq_data << 1;
        if (seq_data == 8'h00) seq_data = 8'h01; // Reset when overflow
        if (!pkt.randomize() with {datain == local::pkt.datain;}) begin
          $fatal(1, "[%0t] %s: Sequential pattern randomization failed", $time, name);
        end
        $display("[%0t] %s: Generated corner case - sequential pattern", $time, name);
      end
    endcase
  endtask: generate_corner_case_packet

  function void calculate_expected_outputs(am2940_packet pkt);
    pkt.expected_address = 8'h00;
    pkt.expected_dataout = pkt.datain;
    pkt.expected_oedata  = 1'b0;
    pkt.expected_cona    = 1'b0;
    pkt.expected_conw    = 1'b0;
    pkt.expected_done    = 1'b0;

    case(pkt.instr)
      3'b000: ; 
      3'b001: begin // READ
        pkt.expected_oedata = 1'b1;
        pkt.expected_done   = 1'b1;
      end
      3'b010: begin // WRITE
        pkt.expected_cona = 1'b1;
        pkt.expected_conw = 1'b1;
        pkt.expected_oedata = 1;
        pkt.expected_done = 1'b0;
      end
      3'b011: begin // EXECUTE
        pkt.expected_cona = 1'b1;
        pkt.expected_conw = 1'b0;
        pkt.expected_done = 1'b1;
      end
      3'b100: begin // RESET
        pkt.expected_cona = 1'b0;
        pkt.expected_conw = 1'b0;
        pkt.expected_done = 1'b1;
      end
      3'b101: begin // STATUS
        pkt.expected_oedata = 1'b1;
        pkt.expected_done   = 1'b1;
      end
      3'b110: begin // CONFIG
        pkt.expected_cona = 1'b1;
        pkt.expected_conw = 1'b1;
        pkt.expected_done = 1'b0;
      end
      3'b111: begin // DEBUG
        pkt.expected_cona = 1'b1;
        pkt.expected_conw = 1'b1;
        pkt.expected_done = 1'b1;
      end
    endcase
  endfunction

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

endclass: am2940_generator

`endif