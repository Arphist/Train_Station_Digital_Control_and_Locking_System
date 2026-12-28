// This module is used as timer of the machine.

module timer (input clk, input start, input [4:0] deadline, output wire is_done);
    wire [4:0] q;

    counter ucounter (
        .is_done(is_done),
        .clk(clk),
        .start(start),
        .deadline(deadline),
        // Count Up -> ud =1
        .ud(1'b0),
        .q(q)
    );
    // is_done changes its value whenever any change in ports occur.
    assign is_done = start && (q == 0);
endmodule