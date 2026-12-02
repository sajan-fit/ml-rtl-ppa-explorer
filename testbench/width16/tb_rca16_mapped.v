`timescale 1ns/1ps

module tb_rca16_mapped;

    reg [15:0] A, B;
    reg Cin;

    wire [15:0] Sum;
    wire Cout;

    reg [16:0] expected;
    integer i;

    rca dut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            A = $random;
            B = $random;
            Cin = $random;

            #5;

            expected = {1'b0, A} + {1'b0, B} + Cin;

            if ({Cout, Sum} !== expected) begin
                $display("FAIL: A=%h B=%h Cin=%b Expected=%h Got=%h",
                         A, B, Cin, expected, {Cout, Sum});
                $finish;
            end
        end

        $display("RCA16 MAPPED NETLIST PASSED: 10000 tests");
        $finish;
    end

endmodule
