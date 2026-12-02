`timescale 1ns/1ps

module tb_rca_gate;

    reg [7:0] A, B;
    reg Cin;
    wire [7:0] Sum;
    wire Cout;
    reg [8:0] expected;

    integer i, j, k;
    integer passed;

    rca dut (
        .A(A), .B(B), .Cin(Cin),
        .Sum(Sum), .Cout(Cout)
    );

    initial begin
        passed = 0;

        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1)
                for (k = 0; k < 2; k = k + 1) begin
                    A = i;
                    B = j;
                    Cin = k;
                    expected = {1'b0,A} + {1'b0,B} + Cin;
                    #1;

                    if ({Cout,Sum} !== expected) begin
                        $display("RCA FAIL A=%d B=%d Cin=%d", A,B,Cin);
                        $display("Expected=%d Actual=%d", expected,{Cout,Sum});
                        $fatal(1);
                    end
                    passed = passed + 1;
                end

        $display("RCA GATE-LEVEL PASS: %0d tests", passed);
        $finish;
    end
endmodule
