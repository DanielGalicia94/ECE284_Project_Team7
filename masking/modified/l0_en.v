// Created by prof. Mingu Kang @VVIP Lab in UCSD ECE department
// Please do not spread this code without permission
// L0 with input-channel enable: a disabled row's FIFO is never written/read and outputs 0.
module l0_en (clk, in, out, rd, wr, o_full, reset, o_ready, row_enable);

  parameter row  = 8;
  parameter bw = 4;

  input  clk;
  input  wr;
  input  rd;
  input  reset;
  input  [row-1:0] row_enable;
  input  [row*bw-1:0] in;
  output [row*bw-1:0] out;
  output o_full;
  output o_ready;

  wire [row-1:0] empty;
  wire [row-1:0] full;
  wire [row*bw-1:0] fifo_out;
  reg  [row-1:0] rd_en;

  assign o_ready = !(|full);
  assign o_full  = |full;

  genvar i;
  generate
  for (i=0; i<row ; i=i+1) begin : row_num
      fifo_depth64 #(.bw(bw)) fifo_instance (
        .rd_clk(clk),
        .wr_clk(clk),
        .rd(rd_en[i] & row_enable[i]),
        .wr(wr & row_enable[i]),
        .o_empty(empty[i]),
        .o_full(full[i]),
        .in(in[bw*(i+1)-1:bw*i]),
        .out(fifo_out[bw*(i+1)-1:bw*i]),
        .reset(reset));
      assign out[bw*(i+1)-1:bw*i] = fifo_out[bw*(i+1)-1:bw*i] & {bw{row_enable[i]}};
  end
  endgenerate

  always @ (posedge clk) begin
      if (reset)
          rd_en <= {row{1'b0}};
      else
          //////////////// version2: read 1 row at a time /////////////////
          rd_en <= {rd_en[row-2:0], rd};
  end

endmodule