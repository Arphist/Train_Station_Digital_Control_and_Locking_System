// This file is used to count.

module counter (input clk, input fpga_freq, input ud, output [4:0] q);
    reg one_hz_clk;
    freq_devider(
        .fpga_freq(fpga_freq),
        .clk(clk),
        out_clk(one_hz_clk)
    );

    JK_Flip_Flop jkff0 (
        .clk(one_hz_clk),
        .j(1'b0)
        .k(1'b0)
        .q(q[0])
    );
    JK_Flip_Flop jkff1 (
        .clk(one_hz_clk),
        .j(1'b0)
        .k(1'b0)
        .q(q[0])
    );
    JK_Flip_Flop jkff2 (
        .clk(one_hz_clk),
        .j(1'b0)
        .k(1'b0)
        .q(q[0])
    );
    JK_Flip_Flop jkff3 (
        .clk(one_hz_clk),
        .j(1'b0)
        .k(1'b0)
        .q(q[0])
    );
    JK_Flip_Flop jkff4 (
        .clk(one_hz_clk),
        .j(1'b0)
        .k(1'b0)
        .q(q[0])
    );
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