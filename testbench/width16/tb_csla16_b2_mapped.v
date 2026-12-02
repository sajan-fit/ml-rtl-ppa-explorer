`timescale 1ns/1ps
module tb_csla16_b2_mapped;
reg [16-1:0] a,b;
reg cin;
wire [16-1:0] sum;
wire cout;
reg [16:0] expected;
integer i;
csla dut(.a(a),.b(b),.cin(cin),.sum(sum),.cout(cout));
initial begin
for(i=0;i<10000;i=i+1) begin
a=$random;
b=$random;
cin=$random;
#1;
expected={1'b0,a}+{1'b0,b}+cin;
if({cout,sum} !== expected) begin
$display("FAIL csla16_b2 at test %0d",i);
$fatal(1);
end
end
$display("PASS csla16_b2: 10000 mapped tests");
$finish;
end
endmodule
