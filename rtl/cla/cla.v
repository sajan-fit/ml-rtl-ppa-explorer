`timescale 1ns/1ps
module cla #(parameter WIDTH = 8)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire cin,
    output wire [WIDTH-1:0] sum,
    output wire cout
);

    localparam STAGES = (WIDTH <= 1) ? 0 : $clog2(WIDTH);

    wire [WIDTH-1:0] p [0:STAGES];
    wire [WIDTH-1:0] g [0:STAGES];
    wire [WIDTH:0] carry;

    assign p[0] = a ^ b;
    assign g[0] = a & b;

    genvar s, i;

    generate
        for (s = 0; s < STAGES; s = s + 1) begin : PREFIX_STAGE
            for (i = 0; i < WIDTH; i = i + 1) begin : PREFIX_BIT

                if (i >= (1 << s)) begin
                    assign p[s+1][i] =
                        p[s][i] & p[s][i-(1 << s)];

                    assign g[s+1][i] =
                        g[s][i] |
                        (p[s][i] & g[s][i-(1 << s)]);
                end
                else begin
                    assign p[s+1][i] = p[s][i];
                    assign g[s+1][i] = g[s][i];
                end

            end
        end
    endgenerate

    assign carry[0] = cin;

    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : SUM_STAGE
            assign carry[i+1] =
                g[STAGES][i] | (p[STAGES][i] & cin);

            assign sum[i] = p[0][i] ^ carry[i];
        end
    endgenerate

    assign cout = carry[WIDTH];

endmodule

