
module core(clk, reset, D_xmem, inst, sfp_out, ofifo_valid);

parameter bw = 4;
parameter psum_bw = 16;
parameter row = 8;
parameter col = 8;

input clk;
input reset;
input [bw*row-1:0] D_xmem; //The only way data gets in. The testbench puts a 32-bit word here and writes it into the activation SRAM or the weight SRAM. One bus serves both because loading happens before computing: activations first, then weights
input [47:0] inst;
output [psum_bw*col-1:0] sfp_out; //This is how the output/results come it. 
output ofifo_valid; //why is this required?


wire [bw*row-1:0] xmem_out;
wire [bw*col-1:0] wmem_out;
wire [psum_bw*col-1:0] corelet_out;



//Note: Every SRAM needs three control signals -> CEN (chip enable, active low). 0 means the SRAM does something this cycle. WEN(write enable, active low): 0 means write, 1 means read . A is the adress (11 bits wide because each SRAM model has 2048 words)

sram_32b_w2048 activation_SRAM(.CLK(clk), .WEN(inst[18]), .CEN(inst[19]), .D(D_xmem), .A(inst[17:7]), .Q(xmem_out));

sram_32b_w2048 weight_SRAM(.CLK(clk), .WEN(inst[36]), .CEN(inst[35]), .D(D_xmem), .A(inst[47:37]), .Q(wmem_out));

corelet #(.bw(bw), .psum_bw(psum_bw), .row(row), .col(col)) corelet_inst (.clk(clk), .reset(reset), .inst(inst[34:0]), .l0_in(xmem_out), .w_in(wmem_out), .out(corelet_out), .ofifo_valid(ofifo_valid));

sram_128b_w2048 psum_SRAM(.CLK(clk), .WEN(inst[31]), .CEN(inst[32]), .D(corelet_out), .A(inst[30:20]), .Q(sfp_out));


endmodule
