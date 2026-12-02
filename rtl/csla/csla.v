
module csla #(
    parameter WIDTH = 8,
    parameter BLOCK_SIZE = 4
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire cin,
    output wire [WIDTH-1:0] sum,
    output wire cout
);

    // Calculate the number of blocks required
    localparam BLOCKS =
        (WIDTH + BLOCK_SIZE - 1) / BLOCK_SIZE;

    // Carry connection between blocks
    wire [BLOCKS:0] carry;

    assign carry[0] = cin;

    genvar i;

    generate
        for (i = 0; i < BLOCKS; i = i + 1) begin : CSLA_BLOCK

            // Handle the last block if it has fewer bits
            localparam BITS =
                (i == BLOCKS-1)
                ? WIDTH - i*BLOCK_SIZE
                : BLOCK_SIZE;

            wire [BITS:0] sum0;
            wire [BITS:0] sum1;

            if (i == 0) begin : FIRST_BLOCK

                // First block uses the actual carry input
                assign sum0 =
                    {1'b0, a[i*BLOCK_SIZE +: BITS]} +
                    {1'b0, b[i*BLOCK_SIZE +: BITS]} +
                    carry[i];

                assign sum[i*BLOCK_SIZE +: BITS] =
                    sum0[BITS-1:0];

                assign carry[i+1] = sum0[BITS];

            end else begin : SELECT_BLOCK

                // Calculate assuming carry-in = 0
                assign sum0 =
                    {1'b0, a[i*BLOCK_SIZE +: BITS]} +
                    {1'b0, b[i*BLOCK_SIZE +: BITS]};

                // Calculate assuming carry-in = 1
                assign sum1 =
                    {1'b0, a[i*BLOCK_SIZE +: BITS]} +
                    {1'b0, b[i*BLOCK_SIZE +: BITS]} + 1'b1;

                // Select the correct result
                assign sum[i*BLOCK_SIZE +: BITS] =
                    carry[i] ? sum1[BITS-1:0]
                             : sum0[BITS-1:0];

                // Select the correct outgoing carry
                assign carry[i+1] =
                    carry[i] ? sum1[BITS]
                             : sum0[BITS];

            end

        end
    endgenerate

    assign cout = carry[BLOCKS];

endmodule
