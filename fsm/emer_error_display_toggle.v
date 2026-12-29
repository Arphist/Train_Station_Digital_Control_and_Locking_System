// Toggles the error display between Err and E--E every second.

module error_display_toggle (
    input clk,
    input enable,
    output reg phase
);

    initial phase = 1'b0;

    always @(posedge clk) begin
        if (!enable)
            phase <= 1'b0;
        else
            phase <= ~phase;
    end

endmodule