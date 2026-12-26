// This file calculates sumations hierarchically

module half_adder (input x, input y, output s, output c);
    xor s1(s,x,y);
    and c_out(c,x,y);
endmodule

module full_adder (input x, input y, input c_in, output s_out, output c_out);
    // using c_in as select in order to control over subtracting and summing
    wire s1, c_out1, c_out2, y_filtered;
    xor bit2(y_filtered,y,c_in);
    half_adder HA1(x,y_filtered,s1,c_out1);
    half_adder HA2(s1,c_in,s_out,c_out2);
    
    or o1(c_out,c_out1,c_out2);
endmodule
