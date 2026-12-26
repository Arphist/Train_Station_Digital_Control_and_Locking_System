// This file calculates sumations hierarchically

module half_adder (input x, input y, output s, output c);
    xor s1(s,a,b);
    and c_out(c,a,b);
endmodule

module full_adder (input x, input y, input c_in, output s_out, output c_out);
    wire s1, c_out1, c_out2;
    half_adder HA1(x,y,s1,c_out1);
               HA2(s1,c_in,s_out,c_out2);
    
    or o1(c_out,c_out1,c_out2);
endmodule