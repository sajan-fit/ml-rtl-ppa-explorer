
module adder_tb;

    reg  [7:0] A, B;
    reg        Cin;
    wire [7:0] Sum;
    wire       Cout;

    rca #(8) dut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    initial begin
        $dumpfile("adder.vcd");
        $dumpvars(0, adder_tb);

        A = 8'd10;
        B = 8'd20;
        Cin = 0;
        #10;

        $display("A=%d B=%d Sum=%d Cout=%b",
                 A, B, Sum, Cout);

        A = 8'd100;
        B = 8'd50;
        Cin = 0;
        #10;

        $display("A=%d B=%d Sum=%d Cout=%b",
                 A, B, Sum, Cout);

        A = 8'd255;
        B = 8'd1;
        Cin = 0;
        #10;

        $display("A=%d B=%d Sum=%d Cout=%b",
                 A, B, Sum, Cout);

        $finish;
    end

endmodule
