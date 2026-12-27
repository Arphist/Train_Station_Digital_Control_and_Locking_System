// This file is used to count.

module counter (input start,input[4:0] deadline,input is_done, input clk, input ud, output wire [4:0] q);
    // if is_done == 1 it means that counting should be stopped so we don't toggle the fist bit.
    wire is_not_done;
    not n6 (is_not_done,is_done);

    JK_Flip_Flop jkff0 (
        .start(start),
        .clk(clk),
        .deadline(deadline[0]),
        .j(is_not_done),
        .k(is_not_done),
        .q(q[0])
    );
    JK_Flip_Flop jkff1 (
        .start(start),
        .clk(clk),
        .deadline(deadline[1]),
        .j(or_out[0]),
        .k(or_out[0]),
        .q(q[1])
    );
    JK_Flip_Flop jkff2 (
        .start(start),
        .clk(clk),
        .deadline(deadline[2]),
        .j(or_out[1]),
        .k(or_out[1]),
        .q(q[2])
    );
    JK_Flip_Flop jkff3 (
        .start(start),
        .clk(clk),
        .deadline(deadline[3]),
        .j(or_out[2]),
        .k(or_out[2]),
        .q(q[3])
    );
    JK_Flip_Flop jkff4 (
        .start(start),
        .clk(clk),
        .deadline(deadline[4]),
        .j(or_out[3]),
        .k(or_out[3]),
        .q(q[4])
    );

    wire ud_not;
    not n5 (ud_not,ud);

    // declaring q_nots
    wire[4:0] q_not;
    not n0(q_not[0],q[0]);
    not n1(q_not[1],q[1]);
    not n2(q_not[2],q[2]);
    not n3(q_not[3],q[3]);
    not n4(q_not[4],q[4]);

    // and-gate outputs
    wire[7:0] and_out;
    and a0 (and_out[0],ud,q[0],is_not_done);
    and a1 (and_out[1],ud_not,q_not[0],is_not_done);
    and a2 (and_out[2],and_out[0],q[1]);
    and a3 (and_out[3],and_out[1],q_not[1]);
    and a4 (and_out[4],and_out[2],q[2]);
    and a5 (and_out[5],and_out[3],q_not[2]);
    and a6 (and_out[6],and_out[4],q[3]);
    and a7 (and_out[7],and_out[5],q_not[3]);
    

    // or_gate outputs
    wire[3:0] or_out;
    or o0 (or_out[0],and_out[0],and_out[1]);
    or o1 (or_out[1],and_out[2],and_out[3]);
    or o2 (or_out[2],and_out[4],and_out[5]);
    or o3 (or_out[3],and_out[6],and_out[7]);

endmodule

// JK_Flip_Flop to remember each bit.

/// The 'loaded' flag indicates whether the initial value has been
// loaded into the flip-flop during the current timer operation.
//
// When start = 0, loaded is cleared so that the next timer operation
// can load a new deadline.
//
// When start becomes 1, the first rising edge of clk loads the
// corresponding deadline bit into q and sets loaded to 1.
//
// On subsequent rising edges, loaded is already 1, so the flip-flop
// performs its normal JK operation and the counter starts counting.
//
// This ensures that deadline is loaded only once per timer operation,
// rather than being loaded again on every clock cycle.
module JK_Flip_Flop (
    input deadline, input start, input clk,
    input j, input k, output reg q
);
    wire q_not;
    not n1(q_not,q);

    reg loaded;
    initial loaded = 1'b0;

    always @(posedge clk) begin
        if (~start) begin
            loaded <= 1'b0;
        end
        else if (~loaded) begin
            q <= deadline;
            loaded <= 1'b1;
        end
        else begin
            case({j,k})
                2'b00 : q <= q;
                2'b01 : q <= 0;
                2'b10 : q <= 1;
                2'b11 : q <= q_not;
            endcase
        end
    end
endmodule