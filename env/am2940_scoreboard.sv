`ifndef AM2940_SCOREBOARD_SV 
`define AM2940_SCOREBOARD_SV
class am2940_scoreboard extends am2940_base_unit;

  am2940_packet_channel driver_chan;
  am2940_packet_channel monitor_chan;

  int passed_count;
  int failed_count;
  int total_count;

  function new(am2940_packet_channel driver_chan, 
               am2940_packet_channel monitor_chan,
               string name = "AM2940_SCOREBOARD", 
               int id = 0);
    super.new(name, id);
    this.driver_chan = driver_chan;
    this.monitor_chan = monitor_chan;
    this.passed_count = 0;
    this.failed_count = 0;
    this.total_count = 0;
  endfunction : new

  task run();
    super.run();
    fork
      process_packets();
    join_none
  endtask : run

  task process_packets();
    $display("[%0t] %s: Starting scoreboard", $time, name);
    forever begin
        am2940_packet exp_pkt;
        am2940_packet act_pkt;
        
        fork
            begin
                driver_chan.get(exp_pkt);
                monitor_chan.get(act_pkt);
                compare_packets(exp_pkt, act_pkt);
            end
            begin
                #1000; 
                $display("[%0t] %s: WARNING - Timeout waiting for packets", $time, name);
            end
        join_any
        disable fork;
    end
endtask

  function void compare_packets(am2940_packet exp_pkt, am2940_packet act_pkt);
    bit passed = 1'b1;
    total_count++;
    $display("[%0t] %s: Comparing packets (ID: %0d)", $time, name, exp_pkt.id);

    if (exp_pkt.instr != act_pkt.instr) begin
      $display("    ERROR: Instruction mismatch! Expected: %0b, Actual: %0b", 
               exp_pkt.instr, act_pkt.instr);
      passed = 1'b0;
    end
    if (exp_pkt.datain != act_pkt.datain) begin
      $display("    ERROR: Data input mismatch! Expected: 0x%0h, Actual: 0x%0h", 
               exp_pkt.datain, act_pkt.datain);
      passed = 1'b0;
    end
    if (exp_pkt.expected_done != act_pkt.expected_done) begin
      $display("    ERROR: Done signal mismatch! Expected: %0b, Actual: %0b", 
               exp_pkt.expected_done, act_pkt.expected_done);
      passed = 1'b0;
    end
    if (exp_pkt.expected_oedata != act_pkt.expected_oedata) begin
      $display("    ERROR: OEDATA mismatch! Expected: %0b, Actual: %0b", 
               exp_pkt.expected_oedata, act_pkt.expected_oedata);
      passed = 1'b0;
    end
    if (exp_pkt.expected_cona != act_pkt.expected_cona) begin
      $display("    ERROR: CONA mismatch! Expected: %0b, Actual: %0b", 
               exp_pkt.expected_cona, act_pkt.expected_cona);
      passed = 1'b0;
    end
    if (exp_pkt.expected_conw != act_pkt.expected_conw) begin
      $display("    ERROR: CONW mismatch! Expected: %0b, Actual: %0b", 
               exp_pkt.expected_conw, act_pkt.expected_conw);
      passed = 1'b0;
    end
    if (passed) begin
      passed_count++;
      $display("    PASS: Transaction verified successfully");
    end
    else begin
      failed_count++;
      $display("    FAIL: Transaction verification failed");
      exp_pkt.print("EXPECTED");
      act_pkt.print("ACTUAL");
    end
    $display("    Scoreboard summary: %0d total, %0d passed, %0d failed", 
             total_count, passed_count, failed_count);
  endfunction : compare_packets

  function void report();
    $display("\n-----------------------------------------");
    $display("AM2940 TEST RESULTS SUMMARY");
    $display("-----------------------------------------");
    $display("Total transactions: %0d", total_count);
    $display("Passed: %0d", passed_count);
    $display("Failed: %0d", failed_count);
    if (total_count > 0)
      $display("Pass rate: %0.2f%%", (passed_count * 100.0) / total_count);
    else
      $display("Pass rate: 0%%");
    $display("-----------------------------------------\n");
    if (failed_count == 0)
      $display("TEST PASSED");
    else
      $display("TEST FAILED");
  endfunction : report

endclass : am2940_scoreboard
`endif