// This module is used to make the frequence of the FPGA 1Hz.

module freq_devider #(parameter[25:0] out_freq = 1'b1,parameter [25:0] fpga_freq = 40_000_000)(input clk, output reg out_clk);
    reg[25:0] counter = 0;
    initial out_clk = 1'b0;
    always @(posedge clk) begin
        if (counter == (fpga_freq/(2*out_freq) - 1)) begin
            out_clk <= ~out_clk;
            counter <= 0; 
        end
        else begin
            counter <= counter + 1;
        end
    end
endmodule