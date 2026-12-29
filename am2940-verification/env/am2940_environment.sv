`ifndef AM2940_ENVIRONMENT_SV
`define AM2940_ENVIRONMENT_SV
class am2940_environment extends am2940_base_unit;

  int num_packets;
  int timeout_value;

  am2940_reset_bfm reset_bfm;
  am2940_generator generator;
  am2940_driver driver;
  am2940_monitor monitor;
  am2940_scoreboard scoreboard;

  am2940_packet_channel gen_drv_mbox;
  am2940_packet_channel drv_sb_mbox;
  am2940_packet_channel mon_sb_mbox;

  virtual am2940_interface.DRV drv_intf;
  virtual am2940_interface.MON mon_intf;

  am2940_base_unit components[$];

  function new(
    virtual am2940_interface.DRV drv_intf,
    virtual am2940_interface.MON mon_intf,
    int num_packets = 10,
    string name = "AM2940_ENV",
    int id = 0
  );
    super.new(name, id);
    this.num_packets = num_packets;
    this.timeout_value = 10000;
    this.drv_intf = drv_intf;
    this.mon_intf = mon_intf;

    gen_drv_mbox = new();
    drv_sb_mbox = new();
    mon_sb_mbox = new();

    reset_bfm = new(drv_intf, "RESET_BFM", 0);
    components.push_back(reset_bfm);

    generator = new(gen_drv_mbox, num_packets, "GENERATOR", 1);
    components.push_back(generator);

    driver = new(gen_drv_mbox, drv_intf, drv_sb_mbox, "DRIVER", 2);
    components.push_back(driver);

    monitor = new(mon_intf, mon_sb_mbox, "MONITOR", 3);
    components.push_back(monitor);
  
    scoreboard = new(drv_sb_mbox, mon_sb_mbox, "SCOREBOARD", 4);
    components.push_back(scoreboard);
  endfunction : new

  task run();
    super.run();

    reset_bfm.run();

    fork
      generator.run();
      driver.run();
      monitor.run();
      scoreboard.run();
    join_none

    wait(generator.num_packets_generated == num_packets);
    $display("[%0t] %s: Generator completed, waiting for processing...", $time, name);
    
    wait(scoreboard.total_count == num_packets);
    $display("[%0t] %s: All packets processed", $time, name);
    

    #100;
    
    scoreboard.report();
    $display("[%0t] %s: Test completed", $time, name);

  endtask : run

endclass : am2940_environment
`endif