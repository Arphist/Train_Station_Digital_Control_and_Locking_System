// This file calculates sumations hierarchically

module half_adder(input x, input y, output s, output c);
    xor s1(s, x, y);
    and c1(c, x, y);
endmodule

module full_adder(
    input x, input y, input c_in,
    output s_out, output c_out
);
    wire s1, c1, c2;

    half_adder HA1(x, y, s1, c1);
    half_adder HA2(s1, c_in, s_out, c2);

    or OR1(c_out, c1, c2);
endmodule
