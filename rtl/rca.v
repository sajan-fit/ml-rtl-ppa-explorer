
module rca #(parameter N = 8)(
    input  [N-1:0] A,
    input  [N-1:0] B,
    input          Cin,
    output [N-1:0] Sum,
    output         Cout
);

    wire [N:0] carry;

    assign carry[0] = Cin;

    genvar i;

    generate
        for (i = 0; i < N; i = i + 1) begin
            assign Sum[i] = A[i] ^ B[i] ^ carry[i];

            assign carry[i+1] =
                (A[i] & B[i]) |
                ((A[i] ^ B[i]) & carry[i]);
        end
    endgenerate

    assign Cout = carry[N];

endmodule


