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
        .j(or_out[0])
        .k(or_out[0])
        .q(q[1])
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

    // declaring q_nots
    wire[4:0] q_not;
    not n0(q_not[0],q[0])
    not n1(q_not[1],q[1])
    not n2(q_not[2],q[2])
    not n3(q_not[3],q[3])
    not n4(q_not[4],q[4])

    // and-gate outputs
    wire[7:0] and_out;
    and a0(and_out[0],ud,q[0]);
    and a1(and_out[1],ud,q_not[0]);

    // or_gate outputs
    wire[2:0] or_out;
    or o0 (or_out[0],and_out[0],and_out[1]);

    // TODO: check newly commited files and also check this entire file.
    // TODO: continue from the second jkff in the circuit scheme.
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