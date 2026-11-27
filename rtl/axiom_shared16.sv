// Digit-reuse candidate: four-bit activation payload plus mode sign bit, INT8 weights.
// Certifier uses two constant thresholds; fallback adds only low-nibble residuals.
module axiom_shared16(input clk,rst_n,input in_valid,output in_ready,input [63:0] in_features,input fault,
 output out_valid,input out_ready,output reg out_class,out_certified,output reg [7:0] out_cycles);
function automatic signed [7:0] weight(input [2:0] i);begin case(i)
3'd0:weight=-8'sd112;
3'd1:weight=8'sd16;
3'd2:weight=8'sd11;
3'd3:weight=8'sd7;
3'd4:weight=-8'sd1;
3'd5:weight=8'sd1;
3'd6:weight=8'sd0;
3'd7:weight=8'sd5;
endcase end endfunction


localparam IDLE=0,FAST=1,RESIDUAL=2,HOLD=3;
reg [1:0] state;reg [2:0] index;reg [63:0] saved;reg signed [15:0] acc;reg fault_seen;
wire [2:0] index1=index+3'd1;
wire signed [7:0] x0=saved[index*8+:8],x1=saved[index1*8+:8];
wire signed [4:0] digit0=state==FAST ? {x0[7],x0[7:4]} : {1'b0,x0[3:0]};
wire signed [4:0] digit1=state==FAST ? {x1[7],x1[7:4]} : {1'b0,x1[3:0]};
wire signed [12:0] p0=digit0*weight(index),p1=digit1*weight(index1);
wire signed [15:0] pair_sum=$signed(p0)+$signed(p1);
wire signed [15:0] next_acc=acc+(state==FAST ? pair_sum*16'sd16 : pair_sum);
wire signed [15:0] lower=next_acc+-1695,upper=next_acc+600;
assign in_ready=state==IDLE;assign out_valid=state==HOLD;
always @(posedge clk)begin
if(!rst_n)begin state<=IDLE;index<=0;saved<=0;acc<=0;fault_seen<=0;out_class<=0;out_certified<=0;out_cycles<=0;end
else begin
if(state==FAST||state==RESIDUAL)begin fault_seen<=fault_seen|fault;out_cycles<=out_cycles+1;end
case(state)
IDLE:if(in_valid)begin saved<=in_features;index<=0;acc<=-2131;fault_seen<=fault;out_cycles<=0;out_certified<=0;state<=FAST;end
FAST:begin acc<=next_acc;
if(index==6)begin
 if(!fault_seen&&!fault&&((lower>=0)||(upper<0)))begin out_class<=lower>=0;out_certified<=1;state<=HOLD;end
 else begin index<=0;state<=RESIDUAL;end
end else index<=index+2;end
RESIDUAL:begin acc<=next_acc;if(index==6)begin out_class<=next_acc>=0;out_certified<=0;state<=HOLD;end else index<=index+2;end
HOLD:if(out_ready)state<=IDLE;
endcase end end
endmodule
module axiom_shared16_term(input signed [7:0] x,w,output signed [15:0] high_product,low_product);
wire signed [4:0] high_digit={x[7],x[7:4]},low_digit={1'b0,x[3:0]};
wire signed [12:0] high_raw=high_digit*w,low_raw=low_digit*w;
assign high_product=$signed(high_raw)*16'sd16;assign low_product=low_raw;
endmodule
