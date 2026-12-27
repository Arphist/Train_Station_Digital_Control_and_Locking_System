// This file is used to count.

module counter (input clk, input fpga_freq, input ud, output [4:0] q);
    
endmodule

// JK_Flip_Flop to remember each bit.
module JK_Flip_Flop (input clk, input j, input k, output q);
    wire q_not;
    not n1(q_not,q);
    always @(posedge clk) begin
        case({j,k})
        2'b00 : q <= q;
        2'b01 : q <= 0; 
        2'b10 : q <= 1;
        2'b11 : q = q_not;
        endcase
    end
endmodule