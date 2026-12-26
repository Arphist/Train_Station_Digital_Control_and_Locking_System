// This module is the combinitional circuit for 'Braking Time Calculator'
module braking_time_calculator(input [2:0] d_in, output [8:0] d_out);
endmodule

// Shifter circuit
module shifter (input [2:0] d_in, output [8:0] d_out);
    // The output must at least have 9 bit
    // input = D
    // output = X = 100D = [8:0] d_out

    d_out = {d_in, 6'b000000} + {d_in, 5'b00000} + {d_in, 2'b00};

endmodule