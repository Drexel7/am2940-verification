`include "am2940_include.sv"
`include "../tests/am2940_basic_test.sv"
`include "../tests/am2940_test_all_random.sv"
`include "../tests/am2940_test_random_delay.sv"
`include "../tests/am2940_test_stress_back_pressure.sv"

module top;

  reg clk;
  reg rst_n;
  am2940_interface intf(clk, rst_n);

  am2940 dut (
    .clk      (intf.clk),
    .instr    (intf.instr),
    .address  (intf.address),
    .datain   (intf.datain),
    .dataout  (intf.dataout),
    .oedata   (intf.oedata),
    .cina     (intf.cina),
    .cinw     (intf.cinw),
    .cona     (intf.cona),
    .conw     (intf.conw),
    .done     (intf.done)
  );

  // Clock generation
  initial clk = 0;
  always #5 clk = ~clk;

  // Virtual interface
  virtual am2940_interface vif;

  // Test instances
  am2940_basic_test               basic_test;
  am2940_test_all_random          all_random_test;
  am2940_test_random_delay        random_delay_test;
  am2940_test_stress_back_pressure stress_test;

  // Reset task
  task apply_reset();
    rst_n = 0;
    #50;
    rst_n = 1;
    @(posedge clk);
  endtask

  // Test execution sequence
  initial begin
    $display("=== STARTING SIMULATION ===");

    vif = intf;

    apply_reset();

    // BASIC TEST
    //$display("\n>>> Running test: BASIC");
    //basic_test = new(vif);
    //basic_test.run();

   // apply_reset();

    // ALL_RANDOM TEST
    //$display("\n>>> Running test: ALL_RANDOM");
    //all_random_test = new(vif);
    //all_random_test.run();

    //apply_reset();

    // RANDOM_DELAY TEST
    //$display("\n>>> Running test: RANDOM_DELAY");
    //random_delay_test = new(vif);
    //random_delay_test.run();

    //apply_reset();

    // STRESS TEST
    $display("\n>>> Running test: STRESS");
    stress_test = new(vif);
    stress_test.run();

    $display("=== END OF SIMULATION ===");
    $finish;
  end

  // VCD dump
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, top);
  end

endmodule
