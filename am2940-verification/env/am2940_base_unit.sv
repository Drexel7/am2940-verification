`ifndef AM2940_BASE_UNIT_SV
`define AM2940_BASE_UNIT_SV

typedef mailbox am2940_packet_channel; 

class am2940_base_unit;

  string name;
  int id;

  function new(string name, int id);
    this.name = name;
    this.id = id;
    $display("[%0t] Created %s instance with ID: %0d", $time, this.name, this.id);
  endfunction: new

  function void display_name();
    $display("[%0t] Component: %s, ID: %0d", $time, this.name, this.id);
  endfunction: display_name

  virtual task run();
    display_name();
  endtask: run

endclass: am2940_base_unit

`endif
