// This module is used as timer of the machine.

module timer #(parameter fpga_freq = 40_000_000)(input clk, input start, input [4:0] deadline, output wire is_done);
    wire one_hz_clk;
    wire [4:0] q;
    freq_devider #(.fpga_freq(fpga_freq))ufd(
        .clk(clk),
        .out_clk(one_hz_clk)
    );
    counter ucounter (
        .is_done(is_done),
        .clk(one_hz_clk),
        .start(start),
        .deadline(deadline),
        // Count Up -> ud =1
        .ud(1'b0),
        .q(q)
    );
    // is_done changes its value whenever any change in ports occur.
    assign is_done = start && (q == 0);
endmodule