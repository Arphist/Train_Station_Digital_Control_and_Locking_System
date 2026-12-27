// This module is used as timer of the machine.

module timer #(parameter fpga_freq = 40_000_000)(input clk,input start, input reg[4:0] deadline, output is_done);
    reg one_hz_clk;
    freq_devider(
        .fpga_freq(fpga_freq),
        .clk(clk),
        .out_clk(one_hz_clk)
    );

    if (start) begin
        reg [4:0] q;
        counter ucounter (
            .clk(one_hz_clk),
            .fpga_freq(fpga_freq),
            // Count Up -> ud =1
            .ud(1'b1)
            .q(q)
        );

        always @ (posedge one_hz_clk) begin
            if (q == deadline) begin
                is_done = 1'b1;
            end
            else begin
                is_done = 1'b0;
            end
        end
    end
endmodule