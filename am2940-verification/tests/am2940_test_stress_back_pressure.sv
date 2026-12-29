`ifndef AM2940_TEST_STRESS_BACK_PRESSURE_SV
`define AM2940_TEST_STRESS_BACK_PRESSURE_SV

class am2940_test_stress_back_pressure;

  virtual am2940_interface intf;
  am2940_environment env;

  function new(virtual am2940_interface intf);
    this.intf = intf;
  endfunction: new

  task run();
    $display("=== START AM2940 STRESS BACK PRESSURE TEST ===");

    // Create environment with high packet count for stress testing
    env = new(intf, intf, 100, "STRESS_ENV", 0);

    // Enable backpressure and stress conditions
    env.driver.enable_backpressure = 1;
    env.driver.backpressure_probability = 30; // 30% chance of backpressure
    env.driver.enable_random_delays = 1;
    env.driver.min_delay = 0;
    env.driver.max_delay = 20; // Larger delay range for stress
    
    // Enable corner case generation
    env.generator.enable_corner_cases = 1;
    env.generator.corner_case_probability = 20; // 20% corner cases
    
    // Monitor with variable delays to simulate real conditions
    env.monitor.enable_random_delays = 1;
    env.monitor.min_delay = 0;
    env.monitor.max_delay = 15;

    // Run the stress test
    env.run();
    
    // Wait for completion with longer timeout due to backpressure
    wait(env.generator.num_packets_generated == 100);
    #5000; // Longer wait time due to backpressure delays
    
    // Print results
    env.scoreboard.report();

    $display("=== END AM2940 STRESS BACK PRESSURE TEST ===");
  endtask: run

endclass: am2940_test_stress_back_pressure
`endif