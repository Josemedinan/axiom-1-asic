module tb;
reg clk=0;always #5 clk=~clk;
reg rst_n=0,in_valid=0,out_ready=0,fault=0;
reg [63:0] in_features=0;
wire in_ready,out_valid,out_class,out_certified;wire[7:0]out_cycles;
axiom_shared16 dut(.*);
integer i,j,score,high,weight,seed=1776,age;reg signed[7:0]x;
function integer w(input integer j);case(j)
0:w=-112;1:w=16;2:w=11;3:w=7;4:w=-1;5:w=1;6:w=0;7:w=5;
endcase endfunction
initial begin
repeat(3)@(negedge clk);rst_n=1;
for(i=0;i<128;i=i+1)begin
while(!in_ready)@(negedge clk);
in_features={$random(seed),$random(seed)};if(i==0)in_features=0;if(i==1)in_features=64'h8080808080808080;
fault=(i%9==0);score=-2131;high=-2131;
for(j=0;j<8;j=j+1)begin x=in_features[j*8+:8];score=score+$signed(x)*w(j);high=high+($signed(x)>>>4)*16*w(j);end
in_valid=1;@(negedge clk);in_valid=0;age=0;
while(!out_valid)begin @(negedge clk);age=age+1;if(age>10)$fatal(1,"Timeout");end
repeat(3)begin
if(!out_valid||out_class!==(score>=0))$fatal(1,"Decision/hold");
if(out_certified!==(!fault&&(high>=1695||high< -600)))$fatal(1,"Certificate");
if(out_cycles!==(out_certified?8'd4:8'd8))$fatal(1,"Latency");@(negedge clk);end
out_ready=1;@(negedge clk);out_ready=0;
end
$display("PASS 128 independent-reference transactions, fallback and backpressure");$finish;
end
endmodule
