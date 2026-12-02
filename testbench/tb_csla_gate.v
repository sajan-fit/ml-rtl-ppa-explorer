`timescale 1ns/1ps

module tb_csla_gate;

    reg [7:0] a, b;
    reg cin;
    wire [7:0] sum;
    wire cout;
    reg [8:0] expected;

    integer i, j, k;
    integer passed;

    csla dut (
        .a(a), .b(b), .cin(cin),
        .sum(sum), .cout(cout)
    );

    initial begin
        passed = 0;

        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1)
                for (k = 0; k < 2; k = k + 1) begin
                    a = i;
                    b = j;
                    cin = k;
                    expected = {1'b0,a} + {1'b0,b} + cin;
                    #1;

                    if ({cout,sum} !== expected) begin
                        $display("CSLA FAIL a=%d b=%d cin=%d", a,b,cin);
                        $display("Expected=%d Actual=%d", expected,{cout,sum});
                        $fatal(1);
                    end
                    passed = passed + 1;
                end

        $display("CSLA GATE-LEVEL PASS: %0d tests", passed);
        $finish;
    end
endmodule
