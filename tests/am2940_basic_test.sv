`ifndef AM2940_BASIC_TEST_SV
`define AM2940_BASIC_TEST_SV
class am2940_basic_test;

  virtual am2940_interface intf;
  am2940_environment env;
  
  function new(virtual am2940_interface intf);
    this.intf = intf;
  endfunction: new

  task run();
    $display("=== START AM2940 BASIC TEST ===");
    
    env = new(intf, intf, 5, "TEST_ENV", 0);
    
    env.run();
    
    $display("=== END AM2940 BASIC TEST ===");
  endtask: run
  
endclass: am2940_basic_test
`endif