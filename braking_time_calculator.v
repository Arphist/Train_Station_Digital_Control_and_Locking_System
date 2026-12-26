// This module is the combinitional circuit for 'Braking Time Calculator'
module braking_time_calculator(input [2:0] d_in;
endmodule

// Distance Shifter circuit
module distance_shifter (input [2:0] d_in, output [9:0] d_out);
    // The output must at least have 9 bits
    // input = D
    // output = X = 100D = [8:0] d_out

    // First addition: a = d6 + d5
    wire [9:0] a;
    wire [10:0] c_out1;
    assign c_out1[0] = 1'b0;
    // Shifted operands (10 bits)
    wire [9:0] d6, d5, d2;
    // D << 6
    assign d6 = {1'b0, d_in, 6'b000000};
    // D << 5
    assign d5 = {2'b00, d_in, 5'b00000};
    // D << 2
    assign d2 = {5'b00000, d_in, 2'b00};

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

    // Second addition: d_out = a + d2
    wire [10:0] c_out2;

    assign c_out2[0] = 1'b0;

    full_adder fx0 (a[0], d2[0], c_out2[0], d_out[0], c_out2[1]);
    full_adder fx1 (a[1], d2[1], c_out2[1], d_out[1], c_out2[2]);
    full_adder fx2 (a[2], d2[2], c_out2[2], d_out[2], c_out2[3]);
    full_adder fx3 (a[3], d2[3], c_out2[3], d_out[3], c_out2[4]);
    full_adder fx4 (a[4], d2[4], c_out2[4], d_out[4], c_out2[5]);
    full_adder fx5 (a[5], d2[5], c_out2[5], d_out[5], c_out2[6]);
    full_adder fx6 (a[6], d2[6], c_out2[6], d_out[6], c_out2[7]);
    full_adder fx7 (a[7], d2[7], c_out2[7], d_out[7], c_out2[8]);
    full_adder fx8 (a[8], d2[8], c_out2[8], d_out[8], c_out2[9]);
    full_adder fx9 (a[9], d2[9], c_out2[9], d_out[9], c_out2[10]);
    
endmodule

// T calculator
