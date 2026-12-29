`ifndef AM2940_TEST_RANDOM_DELAY_SV
`define AM2940_TEST_RANDOM_DELAY_SV

class am2940_test_random_delay;

  virtual am2940_interface intf;
  am2940_environment env;
  
  function new(virtual am2940_interface intf);
    this.intf = intf;
  endfunction: new

  task run();
    $display("=== START AM2940 RANDOM DELAY TEST ===");
    
    // Create environment with moderate packet count
    env = new(intf, intf, 25, "RANDOM_DELAY_ENV", 0);
    
    // Enable random delays in driver and monitor
    env.driver.enable_random_delays = 1;
    env.monitor.enable_random_delays = 1;
    
    // Set delay ranges
    env.driver.min_delay = 1;
    env.driver.max_delay = 10;
    env.monitor.min_delay = 1;
    env.monitor.max_delay = 5;
    
    // Run the test
    env.run();
    
    // Wait for completion
    wait(env.generator.num_packets_generated == 25);
    #1000; // Additional time for last transactions
    
    // Print results
    env.scoreboard.report();
    
    $display("=== END AM2940 RANDOM DELAY TEST ===");
  endtask: run
  
endclass: am2940_test_random_delay
`endif