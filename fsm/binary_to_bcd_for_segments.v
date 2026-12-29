// This is a module that uses Double-Dabble algorithm to turn a binary code into a BCD
// so then we can send the BCD to the FSM and FSM sends it to display.
// Since the used algorithm is not in our course syllabus, almost 90% of the module is written by AI under my mentorship (to be honest).


module binary_to_bcd (
    input [9:0] binary,
    output reg [3:0] thousands,
    output reg [3:0] hundreds,
    output reg [3:0] tens,
    output reg [3:0] ones
);

    reg [25:0] shift_reg;
    integer i;

    always @(*) begin

        // Initialize the shift register.
        shift_reg = 26'b0;

        // Put the binary input in the lower 10 bits.
        shift_reg[9:0] = binary;

        // Double Dabble: Shift-and-Add-3.
        for (i = 0; i < 10; i = i + 1) begin

            if (shift_reg[13:10] >= 5)
                shift_reg[13:10] = shift_reg[13:10] + 4'd3;

            if (shift_reg[17:14] >= 5)
                shift_reg[17:14] = shift_reg[17:14] + 4'd3;

            if (shift_reg[21:18] >= 5)
                shift_reg[21:18] = shift_reg[21:18] + 4'd3;

            if (shift_reg[25:22] >= 5)
                shift_reg[25:22] = shift_reg[25:22] + 4'd3;

            // Shift the entire register one bit to the left.
            shift_reg = shift_reg << 1;

        end

        // Extract the resulting BCD digits.
        thousands = shift_reg[25:22];
        hundreds  = shift_reg[21:18];
        tens      = shift_reg[17:14];
        ones      = shift_reg[13:10];

    end

endmodule
