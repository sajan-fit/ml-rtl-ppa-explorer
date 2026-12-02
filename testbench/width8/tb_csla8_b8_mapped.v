`timescale 1ns/1ps
module tb_csla8_b8_mapped;
reg [8-1:0] a,b;
reg cin;
wire [8-1:0] sum;
wire cout;
reg [8:0] expected;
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
$display("FAIL csla8_b8 at test %0d",i);
$fatal(1);
end
end
$display("PASS csla8_b8: 10000 mapped tests");
$finish;
end
endmodule
