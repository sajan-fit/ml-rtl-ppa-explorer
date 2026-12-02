`timescale 1ns/1ps

module tb_rca16;

    reg [15:0] A, B;
    reg Cin;
    wire [15:0] Sum;
    wire Cout;

    reg [16:0] expected;
    integer i;

    rca #(.N(16)) dut (
        .A(A), .B(B), .Cin(Cin),
        .Sum(Sum), .Cout(Cout)
    );

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            A = $random;
            B = $random;
            Cin = $random;
            #1;

            expected = {1'b0,A} + {1'b0,B} + Cin;

            if ({Cout,Sum} !== expected) begin
                $display("RCA16 FAIL at test %0d", i);
                $fatal;
            end
        end

        $display("RCA16 PASSED: 10000 tests");
        $finish;
    end

endmodule
