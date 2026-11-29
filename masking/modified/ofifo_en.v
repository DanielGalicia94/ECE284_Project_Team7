// Created by prof. Mingu Kang @VVIP Lab in UCSD ECE department
// Please do not spread this code without permission
// OFIFO with output-channel enable: a disabled column is never written, outputs 0,
// and does not block o_valid.
module ofifo_en (clk, in, out, rd, wr, o_valid, reset, o_full, col_enable);

  parameter col  = 8;
  parameter simd = 1;
  parameter bw = 16;

  input  clk;
  input  [col-1:0] wr;
  input  rd;
  input  reset;
  input  [col-1:0] col_enable;
  input  [simd*col*bw-1:0] in;
  output [simd*col*bw-1:0] out;
  output o_full;
  output o_valid;

  wire  [col-1:0] full;
  wire  [col-1:0] empty;
  wire  [simd*col*bw-1:0] fifo_out;

  assign o_full  = |(full & col_enable);
  assign o_valid = &(~empty | ~col_enable);

  genvar i;
  generate
  for (i=0; i < col ; i=i+1) begin : col_idx
      fifo_depth64 #(.bw(bw), .simd(simd)) fifo_instance (
	 .rd_clk(clk),
	 .wr_clk(clk),
	 .rd(rd & col_enable[i]),
	 .wr(wr[i] & col_enable[i]),
	 .in(in[bw*simd*(i+1)-1:bw*simd*i]),
	 .out(fifo_out[bw*simd*(i+1)-1:bw*simd*i]),
	 .o_full(full[i]),
	 .o_empty(empty[i]),
         .reset(reset));
      assign out[bw*simd*(i+1)-1:bw*simd*i] = fifo_out[bw*simd*(i+1)-1:bw*simd*i] & {(bw*simd){col_enable[i]}};
  end
  endgenerate

endmodule