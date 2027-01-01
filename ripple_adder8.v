// One-bit full adder; carry propagates to the next stage.
module full_adder (
    input wire a, b, cin,
    output wire sum, cout
);
    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | (a & cin) | (b & cin);
endmodule

// Eight stages form a ripple-carry chain.
module ripple_adder8 (
    input wire [7:0] a, b,
    input wire cin,
    output wire [7:0] sum,
    output wire cout
);
    wire [8:0] carry;
    assign carry[0] = cin;
    assign cout = carry[8];
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : stage
            full_adder fa (
                .a(a[i]), .b(b[i]), .cin(carry[i]),
                .sum(sum[i]), .cout(carry[i+1])
            );
        end
    endgenerate
endmodule
