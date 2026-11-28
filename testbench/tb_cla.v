`timescale 1ns/1ps

module tb_cla;

    parameter WIDTH = 8;

    reg  [WIDTH-1:0] a, b;
    reg cin;

    wire [WIDTH-1:0] sum;
    wire cout;

    reg [WIDTH:0] expected;

    integer k;
    integer passed;

    cla #(.WIDTH(WIDTH)) DUT (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    task check_result;
    begin
        expected = {1'b0, a} + {1'b0, b} + cin;
        #1;

        if ({cout, sum} !== expected) begin
            $display("FAIL: a=%d b=%d cin=%b", a, b, cin);
            $display("Expected=%d Actual=%d",
                     expected, {cout, sum});
            $fatal;
        end
        else begin
            passed = passed + 1;
        end
    end
    endtask

    initial begin
        passed = 0;

        $dumpfile("simulation/cla.vcd");
        $dumpvars(0, tb_cla);

        // Directed tests
        a = 8'd5;   b = 8'd3;   cin = 0; check_result();
        a = 8'd255; b = 8'd1;   cin = 0; check_result();
        a = 8'd100; b = 8'd50;  cin = 1; check_result();
        a = 8'd0;   b = 8'd0;   cin = 0; check_result();
        a = 8'd255; b = 8'd255; cin = 1; check_result();

        // 100 random tests
        for (k = 0; k < 100; k = k + 1) begin
            a = $random;
            b = $random;
            cin = $random;
            check_result();
        end

        $display("--------------------------------");
        $display("CLA TEST PASSED: %0d tests", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
