interface am2940_interface(input logic clk, input logic rst_n);

  logic [2:0] instr;
  logic [7:0] address;
  logic [7:0] datain; 
  logic [7:0] dataout;
  logic oedata;
  logic cina, cona;
  logic cinw, conw;
  logic done;

  // Clocking block for DUT
  clocking dut_cb @(posedge clk);
    input  instr, datain, cina, cinw;
    output address, dataout, oedata, cona, conw, done;
  endclocking

  // Clocking block for driver
  clocking drv_cb @(posedge clk);
    output instr, datain, cina, cinw;
    input  address, dataout, oedata, cona, conw, done;
  endclocking

  // Clocking block for monitor
  clocking mon_cb @(posedge clk);
    input instr, datain, cina, cinw, address, dataout, oedata, cona, conw, done;
  endclocking

  // Modport pentru DUT
  modport DUT (
    input  clk, rst_n, instr, datain, cina, cinw,
    output address, dataout, oedata, cona, conw, done
  );

  //  Modport pentru driver 
  modport DRV (
    clocking drv_cb,
    input clk, rst_n
  );

  // Modport pentru monitor
  modport MON (
    clocking mon_cb,
    input clk, rst_n
  );

endinterface
