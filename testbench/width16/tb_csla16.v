`timescale 1ns/1ps

module tb_csla16;

    reg [15:0] a, b;
    reg cin;

    wire [15:0] sum4, sum8;
    wire cout4, cout8;

    reg [16:0] expected;
    integer i;

    csla #(.WIDTH(16), .BLOCK_SIZE(4)) dut4 (
        .a(a), .b(b), .cin(cin),
        .sum(sum4), .cout(cout4)
    );

    csla #(.WIDTH(16), .BLOCK_SIZE(8)) dut8 (
        .a(a), .b(b), .cin(cin),
        .sum(sum8), .cout(cout8)
    );

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            a = $random;
            b = $random;
            cin = $random;
            #1;

            expected = {1'b0,a} + {1'b0,b} + cin;

            if ({cout4,sum4} !== expected) begin
                $display("CSLA16 BLOCK4 FAIL at test %0d", i);
                $fatal;
            end

            if ({cout8,sum8} !== expected) begin
                $display("CSLA16 BLOCK8 FAIL at test %0d", i);
                $fatal;
            end
        end

        $display("CSLA16 BLOCK4 PASSED: 10000 tests");
        $display("CSLA16 BLOCK8 PASSED: 10000 tests");
        $finish;
    end

endmodule
