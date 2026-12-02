`timescale 1ns/1ps

module tb_csla16_b4_mapped;

    reg [15:0] a, b;
    reg cin;

    wire [15:0] sum;
    wire cout;

    reg [16:0] expected;
    integer i;

    csla dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            a = $random;
            b = $random;
            cin = $random;

            #5;

            expected = {1'b0, a} + {1'b0, b} + cin;

            if ({cout, sum} !== expected) begin
                $display("FAIL: a=%h b=%h cin=%b Expected=%h Got=%h",
                         a, b, cin, expected, {cout, sum});
                $finish;
            end
        end

        $display("CSLA16 BLOCK4 MAPPED NETLIST PASSED: 10000 tests");
        $finish;
    end

endmodule
