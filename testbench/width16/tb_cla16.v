`timescale 1ns/1ps

module tb_cla16;

    reg [15:0] a, b;
    reg cin;
    wire [15:0] sum;
    wire cout;

    reg [16:0] expected;
    integer i;

    cla #(.WIDTH(16)) dut (
        .a(a), .b(b), .cin(cin),
        .sum(sum), .cout(cout)
    );

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            a = $random;
            b = $random;
            cin = $random;
            #1;

            expected = {1'b0,a} + {1'b0,b} + cin;

            if ({cout,sum} !== expected) begin
                $display("CLA16 FAIL at test %0d", i);
                $fatal;
            end
        end

        $display("CLA16 PASSED: 10000 tests");
        $finish;
    end

endmodule
