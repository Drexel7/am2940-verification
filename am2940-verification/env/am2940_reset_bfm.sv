`ifndef AM2940_RESET_BFM_SV
`define AM2940_RESET_BFM_SV

class am2940_reset_bfm extends am2940_base_unit;

  virtual am2940_interface.DRV intf;

  function new(
    virtual am2940_interface.DRV intf,
    string name,
    int id
  );
    super.new(name, id);
    this.intf = intf;
  endfunction

  task run();
    super.run();
    
    $display("[%0t] %s: Reset BFM starting, rst_n = %0b", $time, name, intf.rst_n);
    
    if (intf.rst_n == 1'b0) begin
      $display("[%0t] %s: Reset is active, waiting for release", $time, name);
      wait (intf.rst_n == 1'b1);
      $display("[%0t] %s: Reset released", $time, name);
    end else begin
      $display("[%0t] %s: Reset already inactive", $time, name);
    end


    repeat(5) @(posedge intf.clk);
    $display("[%0t] %s: Reset BFM completed - system ready", $time, name);
  endtask

endclass

`endif