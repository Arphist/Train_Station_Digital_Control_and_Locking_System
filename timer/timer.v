// This module is used as timer of the machine.

module timer (
    input clk,
    input start,
    input [4:0] deadline,
    output wire is_done
);

    wire [4:0] q;
    reg timer_loaded;

    // at first we set the timer_loaded to 0 so we will prevent timer to set is_done early to 1.
    initial timer_loaded = 1'b0;

    // and make it 1 only when the start becomes 1.
    always @(posedge clk) begin
        if (!start)
            timer_loaded <= 1'b0;
        else
            timer_loaded <= 1'b1;
    end
    // when start turns to 1, counter starts and ...
    counter ucounter (
        .is_done(is_done),
        .clk(clk),
        .start(start),
        .deadline(deadline),
        .ud(1'b0),
        .q(q)
    );

    // ... is_done is still 0 and when the q==0 we will have start == timer_load == 1.

    // in the first edge the only preventer of the is_done turning to 1 is time_loader.
    assign is_done = start && timer_loaded && (q == 0);

endmodule