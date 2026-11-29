`timescale 1ns / 1ps

module corelet(clk, reset, inst, l0_in, sfp_in, out, ofifo_valid, fifo_out, row_enable, col_enable);

parameter col = 8;
parameter row = 8;
parameter bw = 4;
parameter bw_psum = 2*bw+8;

input  clk;
input  reset;
input  [row-1:0] row_enable;
input  [col-1:0] col_enable;
input  [33:0] inst; 
input  [row*bw-1:0] l0_in;
input  [bw_psum*col-1:0] sfp_in;
output ofifo_valid;
output [bw_psum*col-1:0] out;
output [bw_psum*col-1:0] fifo_out; 

wire  [row*bw-1:0] l0_out;
wire  [bw_psum*col-1:0] fifo_out;
wire  [bw_psum*col-1:0] sfp_out;
wire  [bw_psum*col-1:0] array_out;

wire  l0_rd;
wire  l0_wr;
wire  l0_valid;
wire  [col-1:0] fifo_wr;
wire  fifo_rd;
wire  fifo_valid;
wire  acc;
wire  relu;
wire  first_acc;
//wire  sfp_wr;
//reg  [3:0] sfp_wr_add;

//value assign
assign out = sfp_out;
assign ofifo_valid = fifo_valid;
//inst assignment
assign acc = inst[33];
assign fifo_rd = inst[6];
assign relu = inst[5]; //since we are not using ififo, I borrow its control signals for sfp
assign first_acc = inst[4];
assign l0_rd = inst[3];
assign l0_wr = inst[2];


// l0_en #(.bw(bw), .row(row)) l0_inst ( //for the modified code
l0 #(.bw(bw), .row(row)) l0_inst (
        .clk(clk),
        .in(l0_in),
        .out(l0_out),
        .rd(l0_rd),
        .wr(l0_wr),
        .o_full(),
        .reset(reset),
        .o_ready(l0_valid),
        //.row_enable(row_enable)   // this is made for the midified code
);

mac_array #(.bw(bw), .psum_bw(bw_psum), .col(col), .row(row)) mac_array_instance (
        .clk(clk), 
        .reset(reset), 
        .row_enable(row_enable),
        .col_enable(col_enable),
        .out_s(array_out),
        .in_w(l0_out),
        .in_n({(col*bw_psum){1'b0}}),
        .inst_w(inst[1:0]),     
        .valid(fifo_wr)
);

// ofifo_en #(.bw(bw_psum), .col(col)) ofifo_inst (   // for the modified code
ofifo #(.bw(bw_psum), .col(col)) ofifo_inst (
        .clk(clk),
        .reset(reset),
        .in(array_out),
        .wr(fifo_wr),
        .rd(fifo_rd),
        .o_valid(fifo_valid),
        .out(fifo_out),
        //.col_enable(col_enable)                 // this is made for the midified code
);

sfp #(.col(col), .psum_bw(bw_psum))sfp_inst (
        .clk(clk),
        .reset(reset),
        .in(sfp_in),
        .out(sfp_out),
        .acc(acc),
        .first_acc(first_acc),
        .relu(relu)
);

endmodule
