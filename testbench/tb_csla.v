
`timescale 1ns/1ps

module tb_csla;

    reg  [7:0] a, b;
    reg        cin;

    wire [7:0] sum;
    wire       cout;

    reg [8:0] expected;

    integer i, j, k;

    // CSLA circuit under test
    csla #(
        .WIDTH(8),
        .BLOCK_SIZE(4)
    ) uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin

        $dumpfile("simulation/csla_test.vcd");
        $dumpvars(0, tb_csla);

        // Test every possible 8-bit input combination
        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin

                    a = i;
                    b = j;
                    cin = k;

                    // Calculate the expected answer
                    expected =
                        {1'b0, a} + {1'b0, b} + cin;

                    #1;

                    // Compare CSLA output with expected output
                    if ({cout, sum} !== expected) begin

                        $display("CSLA ERROR!");
                        $display("A=%d B=%d Cin=%d", a, b, cin);
                        $display("Expected=%b Actual=%b",
                                 expected, {cout, sum});

                        $fatal(1);

                    end

                end
            end
        end

        $display("--------------------------------");
        $display("SUCCESS: All 131072 CSLA tests passed!");
        $display("--------------------------------");

        $finish;

    end

endmodule
