// This file is the combinitional circuit for 'Braking Time Calculator'

// braking time calculator
module braking_time_calculator(input[2:0] d, input[1:0] k, output [9:0] t,output is_negative);
    wire[9:0] x;
    wire[9:0] q;
    wire[6:0] v;
    x_calculator ux(
        .d(d),
        .x(x)
    );
    q_calculator uq(
        .x(x),
        .k(k),
        .q(q)
    );
    v_calculator uv(
        .k(k),
        .v(v)
    );
    t_calculator ut(
        .q(q),
        .v(v),
        .t(t),
        .is_negative(is_negative)
    );
endmodule

//X calculator - Distance Shifter circuit
module x_calculator (input [2:0] d, output [9:0] x);
    // The output must at least have 9 bits
    // input = D
    // output = X = 100D = [8:0] x

    // First addition: a = d6 + d5
    wire [9:0] a;
    wire [10:0] c_out1;
    assign c_out1[0] = 1'b0;
    // Shifted operands (10 bits)
    wire [9:0] d6, d5, d2;
    // D << 6
    assign d6 = {1'b0, d, 6'b000000};
    // D << 5
    assign d5 = {2'b00, d, 5'b00000};
    // D << 2
    assign d2 = {5'b00000, d, 2'b00};

    full_adder fa0 (d6[0], d5[0], c_out1[0], a[0], c_out1[1]);
    full_adder fa1 (d6[1], d5[1], c_out1[1], a[1], c_out1[2]);
    full_adder fa2 (d6[2], d5[2], c_out1[2], a[2], c_out1[3]);
    full_adder fa3 (d6[3], d5[3], c_out1[3], a[3], c_out1[4]);
    full_adder fa4 (d6[4], d5[4], c_out1[4], a[4], c_out1[5]);
    full_adder fa5 (d6[5], d5[5], c_out1[5], a[5], c_out1[6]);
    full_adder fa6 (d6[6], d5[6], c_out1[6], a[6], c_out1[7]);
    full_adder fa7 (d6[7], d5[7], c_out1[7], a[7], c_out1[8]);
    full_adder fa8 (d6[8], d5[8], c_out1[8], a[8], c_out1[9]);
    full_adder fa9 (d6[9], d5[9], c_out1[9], a[9], c_out1[10]);

    // Second addition: x = a + d2
    wire [10:0] c_out2;

    assign c_out2[0] = 1'b0;

    full_adder fx0 (a[0], d2[0], c_out2[0], x[0], c_out2[1]);
    full_adder fx1 (a[1], d2[1], c_out2[1], x[1], c_out2[2]);
    full_adder fx2 (a[2], d2[2], c_out2[2], x[2], c_out2[3]);
    full_adder fx3 (a[3], d2[3], c_out2[3], x[3], c_out2[4]);
    full_adder fx4 (a[4], d2[4], c_out2[4], x[4], c_out2[5]);
    full_adder fx5 (a[5], d2[5], c_out2[5], x[5], c_out2[6]);
    full_adder fx6 (a[6], d2[6], c_out2[6], x[6], c_out2[7]);
    full_adder fx7 (a[7], d2[7], c_out2[7], x[7], c_out2[8]);
    full_adder fx8 (a[8], d2[8], c_out2[8], x[8], c_out2[9]);
    full_adder fx9 (a[9], d2[9], c_out2[9], x[9], c_out2[10]);
    
endmodule

// Q calculator
// Calculates q = x >> k using a 4-to-1 multiplexer.
module q_calculator (
    input [9:0] x,
    input [1:0] k,
    output [9:0] q
);

    // Four possible right shifts
    wire [9:0] I0, I1, I2, I3;

    assign I0 = x;
    assign I1 = {1'b0, x[9:1]};
    assign I2 = {2'b00, x[9:2]};
    assign I3 = {3'b000, x[9:3]};

    // Decoder
    wire [1:0] k_not;
    not n0(k_not[0], k[0]);
    not n1(k_not[1], k[1]);

    wire s0, s1, s2, s3;

    and a0(s0, k_not[1], k_not[0]);
    and a1(s1, k_not[1], k[0]);
    and a2(s2, k[1], k_not[0]);
    and a3(s3, k[1], k[0]);

    // Multiplexer: gate-level implementation
    wire [9:0] o0, o1, o2, o3;

    and g0(o0, I0, {10{s0}});
    and g1(o1, I1, {10{s1}});
    and g2(o2, I2, {10{s2}});
    and g3(o3, I3, {10{s3}});

    or g4(q, o0, o1, o2, o3);

endmodule

// v calculator - decoder
// Calculates v according to the 2-bit speed code k.
module v_calculator (
    input [1:0] k,
    output [6:0] v
);

    // Decoder
    wire [1:0] k_not;
    not n0(k_not[0], k[0]);
    not n1(k_not[1], k[1]);

    wire [3:0] D;

    and a0(D[0], k_not[1], k_not[0]);
    and a1(D[1], k_not[1], k[0]);
    and a2(D[2], k[1], k_not[0]);
    and a3(D[3], k[1], k[0]);

    // Gate-level output generation
    wire [6:0] o0, o1, o2, o3;
    // {7{D0)}} repeats D0, 7 times.
    and g0(o0, 7'b0001010, {7{D[0]}}); // 10
    and g1(o1, 7'b0010100, {7{D[1]}}); // 20
    and g2(o2, 7'b0101000, {7{D[2]}}); // 40
    and g3(o3, 7'b1010000, {7{D[3]}}); // 80

    or g4(v, o0, o1, o2, o3);

endmodule

// T calculator - the subtractor
// Calculates t = q - v using two's complement.
module t_calculator (
    input [9:0] q,
    input [6:0] v,
    output [9:0] t,
    output is_negative
);

    // Extend v to 10 bits
    wire [9:0] new_v;
    assign new_v = {3'b000, v};

    // One's complement using NOT gates
    wire [9:0] new_v_prime;

    not n0(new_v_prime[0], new_v[0]);
    not n1(new_v_prime[1], new_v[1]);
    not n2(new_v_prime[2], new_v[2]);
    not n3(new_v_prime[3], new_v[3]);
    not n4(new_v_prime[4], new_v[4]);
    not n5(new_v_prime[5], new_v[5]);
    not n6(new_v_prime[6], new_v[6]);
    not n7(new_v_prime[7], new_v[7]);
    not n8(new_v_prime[8], new_v[8]);
    not n9(new_v_prime[9], new_v[9]);

    // Ripple-carry subtraction
    wire [10:0] c_out;
    assign c_out[0] = 1'b1;

    full_adder ft0 (q[0], new_v_prime[0], c_out[0], t[0], c_out[1]);
    full_adder ft1 (q[1], new_v_prime[1], c_out[1], t[1], c_out[2]);
    full_adder ft2 (q[2], new_v_prime[2], c_out[2], t[2], c_out[3]);
    full_adder ft3 (q[3], new_v_prime[3], c_out[3], t[3], c_out[4]);
    full_adder ft4 (q[4], new_v_prime[4], c_out[4], t[4], c_out[5]);
    full_adder ft5 (q[5], new_v_prime[5], c_out[5], t[5], c_out[6]);
    full_adder ft6 (q[6], new_v_prime[6], c_out[6], t[6], c_out[7]);
    full_adder ft7 (q[7], new_v_prime[7], c_out[7], t[7], c_out[8]);
    full_adder ft8 (q[8], new_v_prime[8], c_out[8], t[8], c_out[9]);
    full_adder ft9 (q[9], new_v_prime[9], c_out[9], t[9], c_out[10]);

    not c_out_not(is_negative,c_out[10]);
endmodule