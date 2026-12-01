
`timescale 1ns/1ps

module tb_all_adders;

    parameter WIDTH = 8;

    reg [WIDTH-1:0] a, b;
    reg cin;

    wire [WIDTH-1:0] rca_sum, cla_sum, csla_sum;
    wire rca_cout, cla_cout, csla_cout;

    reg [WIDTH:0] expected;

    integer i, j, k;
    integer rca_pass, cla_pass, csla_pass;

    // Ripple Carry Adder
    rca #(.N(WIDTH)) RCA (
        .A(a), .B(b), .Cin(cin),
        .Sum(rca_sum), .Cout(rca_cout)
    );

    // Carry Lookahead Adder
    cla #(.WIDTH(WIDTH)) CLA (
        .a(a), .b(b), .cin(cin),
        .sum(cla_sum), .cout(cla_cout)
    );

    // Carry Select Adder
    csla #(.WIDTH(WIDTH), .BLOCK_SIZE(4)) CSLA (
        .a(a), .b(b), .cin(cin),
        .sum(csla_sum), .cout(csla_cout)
    );

    initial begin

        rca_pass = 0;
        cla_pass = 0;
        csla_pass = 0;

        // Exhaustive verification
        for (i = 0; i < (1 << WIDTH); i = i + 1) begin
            for (j = 0; j < (1 << WIDTH); j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin

                    a = i;
                    b = j;
                    cin = k;

                    expected =
                        {1'b0, a} + {1'b0, b} + cin;

                    #1;

                    // RCA check
                    if ({rca_cout, rca_sum} !== expected) begin
                        $display("RCA FAILED: A=%d B=%d Cin=%b",
                                 a, b, cin);
                        $display("Expected=%b Actual=%b",
                                 expected, {rca_cout, rca_sum});
                        $fatal(1);
                    end
                    rca_pass = rca_pass + 1;

                    // CLA check
                    if ({cla_cout, cla_sum} !== expected) begin
                        $display("CLA FAILED: A=%d B=%d Cin=%b",
                                 a, b, cin);
                        $display("Expected=%b Actual=%b",
                                 expected, {cla_cout, cla_sum});
                        $fatal(1);
                    end
                    cla_pass = cla_pass + 1;

                    // CSLA check
                    if ({csla_cout, csla_sum} !== expected) begin
                        $display("CSLA FAILED: A=%d B=%d Cin=%b",
                                 a, b, cin);
                        $display("Expected=%b Actual=%b",
                                 expected, {csla_cout, csla_sum});
                        $fatal(1);
                    end
                    csla_pass = csla_pass + 1;

                end
            end
        end

        $display("====================================");
        $display("COMBINED VERIFICATION RESULTS");
        $display("====================================");
        $display("RCA  PASSED: %0d", rca_pass);
        $display("CLA  PASSED: %0d", cla_pass);
        $display("CSLA PASSED: %0d", csla_pass);
        $display("====================================");
        $display("ALL THREE ADDERS VERIFIED!");
        $display("====================================");

        $finish;
    end

endmodule

