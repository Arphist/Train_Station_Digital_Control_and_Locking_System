// This module is used to make the frequence of the FPGA 1Hz.

module freq_devider #(parameter out_freq = 1)(input fpga_freq, input clk, output out_clk);
    reg[24:0] counter = 0;
    always @(posedge clk) begin
        if (counter == (fpga_freq/(2*out_freq) - 1)) begin
            out_clk <= ~out_clk
            counter <= 0; 
        end
        else begin
            counter <= counter + 1;
        end
    end
endmodule