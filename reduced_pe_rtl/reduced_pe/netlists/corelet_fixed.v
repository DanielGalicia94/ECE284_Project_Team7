// Fixed-size synthesis entry points. All physical lanes are active.
// Host supplies compacted inputs and consumes compacted outputs.

module corelet_8x8 (clk, reset, inst, l0_in, sfp_in, out, ofifo_valid, fifo_out);
    input clk, reset;
    input [33:0] inst;
    input [31:0] l0_in;
    input [127:0] sfp_in;
    output [127:0] out, fifo_out;
    output ofifo_valid;
    corelet #(.row(8), .col(8), .bw(4), .bw_psum(16)) impl (
        .clk(clk), .reset(reset), .inst(inst), .l0_in(l0_in),
        .sfp_in(sfp_in), .out(out), .ofifo_valid(ofifo_valid),
        .fifo_out(fifo_out), .row_enable(8'b11111111),
        .col_enable(8'b11111111));
endmodule

module corelet_4x4 (clk, reset, inst, l0_in, sfp_in, out, ofifo_valid, fifo_out);
    input clk, reset;
    input [33:0] inst;
    input [15:0] l0_in;
    input [63:0] sfp_in;
    output [63:0] out, fifo_out;
    output ofifo_valid;
    corelet #(.row(4), .col(4), .bw(4), .bw_psum(16)) impl (
        .clk(clk), .reset(reset), .inst(inst), .l0_in(l0_in),
        .sfp_in(sfp_in), .out(out), .ofifo_valid(ofifo_valid),
        .fifo_out(fifo_out), .row_enable(4'b1111),
        .col_enable(4'b1111));
endmodule

module corelet_2x2 (clk, reset, inst, l0_in, sfp_in, out, ofifo_valid, fifo_out);
    input clk, reset;
    input [33:0] inst;
    input [7:0] l0_in;
    input [31:0] sfp_in;
    output [31:0] out, fifo_out;
    output ofifo_valid;
    corelet #(.row(2), .col(2), .bw(4), .bw_psum(16)) impl (
        .clk(clk), .reset(reset), .inst(inst), .l0_in(l0_in),
        .sfp_in(sfp_in), .out(out), .ofifo_valid(ofifo_valid),
        .fifo_out(fifo_out), .row_enable(2'b11),
        .col_enable(2'b11));
endmodule

module corelet_1x1 (clk, reset, inst, l0_in, sfp_in, out, ofifo_valid, fifo_out);
    input clk, reset;
    input [33:0] inst;
    input [3:0] l0_in;
    input [15:0] sfp_in;
    output [15:0] out, fifo_out;
    output ofifo_valid;
    corelet #(.row(1), .col(1), .bw(4), .bw_psum(16)) impl (
        .clk(clk), .reset(reset), .inst(inst), .l0_in(l0_in),
        .sfp_in(sfp_in), .out(out), .ofifo_valid(ofifo_valid),
        .fifo_out(fifo_out), .row_enable(1'b1),
        .col_enable(1'b1));
endmodule
