`ifndef AM2940_PACKET_SV
`define AM2940_PACKET_SV
class am2940_packet;

  rand bit [2:0] instr;
  rand bit [7:0] datain;
  
  bit [7:0] expected_address;
  bit [7:0] expected_dataout;
  bit expected_oedata;
  bit expected_cona;
  bit expected_conw;
  bit expected_done;
  
  int id;
  static int packet_count = 0;
  
  constraint valid_instr {
    instr inside {[3'b000:3'b111]};
  }
  
  constraint valid_data {
    datain inside {[8'h00:8'hFF]};
  }

  constraint instr_distribution {

    instr dist {
      3'b000 := 20, // NOP
      3'b001 := 20, // READ
      3'b010 := 20, // WRITE
      3'b011 := 20, // EXECUTE
      3'b100 := 10, // RESET
      3'b101 := 5,  // STATUS
      3'b110 := 3,  // CONFIG
      3'b111 := 2   // DEBUG
    };
  }
  
  // Constructor
  function new();
    id = packet_count++;
  endfunction
  
  function am2940_packet copy();
    copy = new();
    copy.instr = this.instr;
    copy.datain = this.datain;
    copy.expected_address = this.expected_address;
    copy.expected_dataout = this.expected_dataout;
    copy.expected_oedata = this.expected_oedata;
    copy.expected_cona = this.expected_cona;
    copy.expected_conw = this.expected_conw;
    copy.expected_done = this.expected_done;
    copy.id = this.id;
  endfunction: copy
  
  // Print packet details
  function void print(string tag = "");
    string instr_name;
    
    case(instr)
      3'b000: instr_name = "NOP";
      3'b001: instr_name = "READ";
      3'b010: instr_name = "WRITE";
      3'b011: instr_name = "EXECUTE";
      3'b100: instr_name = "RESET";
      3'b101: instr_name = "STATUS";
      3'b110: instr_name = "CONFIG";
      3'b111: instr_name = "DEBUG";
      default: instr_name = "UNKNOWN";
    endcase
    
    $display("[%0t] %s Packet[%0d]: instr=%s(0b%0b), datain=0x%0h", 
             $time, tag, id, instr_name, instr, datain);
             
    if (tag == "EXPECTED" || tag == "ACTUAL") begin
      $display("          address=0x%0h, dataout=0x%0h, oedata=%0b, cona=%0b, conw=%0b, done=%0b",
               expected_address, expected_dataout, expected_oedata, expected_cona, expected_conw, expected_done);
    end
  endfunction: print
  
endclass: am2940_packet

`endif