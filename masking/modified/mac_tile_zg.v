// Created by prof. Mingu Kang @VVIP Lab in UCSD ECE department
// Please do not spread this code without permission
// Combined masking + zero-gating tile:
//   pe_enable (row_enable & col_enable) : runtime structured pruning (works with unpruned weights)
//   w_zero_q  (weight == 0, set at load) : static zero weights
//   ~|a_q     (activation == 0)          : dynamic zero activations (ReLU)
// When any of these is true the MAC inputs (multiplier AND adder) are forced to 0
// and the incoming psum is passed straight south (out_s = c_q).
module mac_tile_zg (clk, out_s, in_w, out_e, in_n, inst_w, inst_e, reset, pe_enable);

parameter bw = 4;
parameter psum_bw = 16;

output [psum_bw-1:0] out_s;
input  [bw-1:0] in_w; // inst[1]:execute, inst[0]: kernel loading
output [bw-1:0] out_e;
input  [1:0] inst_w;
output [1:0] inst_e;
input  [psum_bw-1:0] in_n;
input  clk;
input  reset;
input  pe_enable;

reg [bw-1:0] a_q;
reg [bw-1:0] b_q;
reg [psum_bw-1:0] c_q;
reg load_ready_q;
reg [1:0] inst_q;
reg w_zero_q;                                     // guard bit: stationary weight is 0

wire [psum_bw-1:0] mac_out;
wire skip = ~pe_enable | w_zero_q | ~|a_q;        // nothing useful to compute this cycle
wire [bw-1:0]      mac_a = a_q & {bw{~skip}};     // isolate multiplier input
wire [psum_bw-1:0] mac_c = c_q & {psum_bw{~skip}};// isolate adder input

assign out_s = skip ? c_q : mac_out;              // bypass: 0 + c_q = c_q
assign out_e = a_q;
assign inst_e = inst_q;

always @(posedge clk) begin
        if (reset) begin
                a_q <= 0;
                b_q <= 0;
                c_q <= 0;
                load_ready_q <= 1;
                inst_q <= 0;
                w_zero_q <= 1'b1;                 // b_q resets to 0
        end else begin
                inst_q[1] <= inst_w[1];

                if (~load_ready_q) begin
                        inst_q[0] <= inst_w[0];
                end

                if (inst_w[0] && load_ready_q) begin
                        // Keep load sequencing intact even for disabled PEs.
                        if (pe_enable) begin
                                b_q <= in_w;
                                w_zero_q <= ~|in_w;
                        end
                        load_ready_q <= 1'b0;
                end

                if (inst_w[0] || inst_w[1]) begin
                        a_q <= in_w;
                end

                c_q <= in_n;
        end
end

mac #(.bw(bw), .psum_bw(psum_bw)) mac_instance (
        .a(mac_a),
        .b(b_q),
        .c(mac_c),
	.out(mac_out)
);

endmodule