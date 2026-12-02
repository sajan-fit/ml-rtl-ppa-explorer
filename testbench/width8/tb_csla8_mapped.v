`timescale 1ns/1ps

module tb_csla8_mapped;

    reg [7:0] a, b;
    reg cin;

    wire [7:0] sum;
    wire cout;

    reg [8:0] expected;
    integer i, j, k;
    integer errors;

    csla dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        errors = 0;

        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin

                    a = i;
                    b = j;
                    cin = k;

                    expected = i + j + k;

                    #1;

                    if ({cout, sum} !== expected) begin
                        errors = errors + 1;
                    end
                end
            end
        end

        if (errors == 0)
            $display("PASS: All 131072 vectors passed");

        else
            $display("FAIL: %0d errors", errors);

        $finish;
    end

endmodule
