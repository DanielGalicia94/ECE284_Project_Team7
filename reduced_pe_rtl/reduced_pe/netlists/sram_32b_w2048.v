// Created by prof. Mingu Kang @VVIP Lab in UCSD ECE department
// Please do not spread this code without permission 
module sram_32b_w2048 (CLK, D, Q, CEN, WEN, A);
    
  input  CLK;
  input  WEN;
  input  CEN;
  input  [DATA_WIDTH-1:0] D;
  input  [10:0] A;
  output [DATA_WIDTH-1:0] Q;
  
  parameter num = 2048;
  parameter DATA_WIDTH = 32;
  reg [DATA_WIDTH-1:0] memory [num-1:0];
  reg [10:0] add_q;
  assign Q = memory[add_q];

  always @ (posedge CLK) begin

   if (!CEN && WEN) // read 
      add_q <= A;
   if (!CEN && !WEN) // write
      memory[A] <= D; 

  end

endmodule
