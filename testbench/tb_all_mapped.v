`timescale 1ns/1ps

module tb_all_mapped;

    reg [7:0] a, b;
    reg cin;

    wire [7:0] rca_sum, cla_sum, csla_sum;
    wire rca_cout, cla_cout, csla_cout;

    reg [8:0] expected;

    integer i, j, k;
    integer rca_pass, cla_pass, csla_pass;

    rca rca_dut (
        .A(a), .B(b), .Cin(cin),
        .Sum(rca_sum), .Cout(rca_cout)
    );

    cla cla_dut (
        .a(a), .b(b), .cin(cin),
        .sum(cla_sum), .cout(cla_cout)
    );

    csla csla_dut (
        .a(a), .b(b), .cin(cin),
        .sum(csla_sum), .cout(csla_cout)
    );

    initial begin
        rca_pass = 0;
        cla_pass = 0;
        csla_pass = 0;

        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin

                    a = i;
                    b = j;
                    cin = k;

                    expected = {1'b0, a} + {1'b0, b} + cin;

                    #1;

                    if ({rca_cout, rca_sum} !== expected)
                        $fatal(1, "RCA FAIL: A=%d B=%d Cin=%d", a,b,cin);
                    else
                        rca_pass = rca_pass + 1;

                    if ({cla_cout, cla_sum} !== expected)
                        $fatal(1, "CLA FAIL: A=%d B=%d Cin=%d", a,b,cin);
                    else
                        cla_pass = cla_pass + 1;

                    if ({csla_cout, csla_sum} !== expected)
                        $fatal(1, "CSLA FAIL: A=%d B=%d Cin=%d", a,b,cin);
                    else
                        csla_pass = csla_pass + 1;

                end
            end
        end

        $display("RCA MAPPED PASSED: %0d", rca_pass);
        $display("CLA MAPPED PASSED: %0d", cla_pass);
        $display("CSLA MAPPED PASSED: %0d", csla_pass);

        $display("ALL MAPPED ADDER TESTS PASSED");
        $finish;
    end

endmodule
