`ifndef AM2940_TEST_ALL_RANDOM_SV
`define AM2940_TEST_ALL_RANDOM_SV

class am2940_test_all_random;

  virtual am2940_interface intf;
  am2940_environment env;

  function new(virtual am2940_interface intf);
    this.intf = intf;
  endfunction: new

  task run();
    $display("=== START AM2940 ALL RANDOM TEST ===");


    env = new(intf, intf, 50, "ALL_RANDOM_ENV", 0);


    env.driver.enable_random_delays = 1;
    env.driver.enable_backpressure = 1;
    env.driver.min_delay = 0;
    env.driver.max_delay = 15;
    env.driver.backpressure_probability = $urandom_range(10, 40);
    
    env.monitor.enable_random_delays = 1;
    env.monitor.min_delay = 0;
    env.monitor.max_delay = 10;
    
    // Enable all generator features
    env.generator.enable_corner_cases = 1;
    env.generator.corner_case_probability = $urandom_range(15, 25);
    env.generator.enable_burst_mode = 1;
    env.generator.burst_probability = $urandom_range(5, 15);
    
    $display("Test configuration:");
    $display("  - Backpressure probability: %0d%%", env.driver.backpressure_probability);
    $display("  - Corner case probability: %0d%%", env.generator.corner_case_probability);
    $display("  - Burst mode probability: %0d%%", env.generator.burst_probability);

    env.run();
    
    wait(env.generator.num_packets_generated == 50);
    #2000; 
    

    env.scoreboard.report();

    $display("=== END AM2940 ALL RANDOM TEST ===");
  endtask: run

endclass: am2940_test_all_random
`endif