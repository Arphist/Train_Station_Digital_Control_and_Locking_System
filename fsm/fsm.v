// The finite state machine

module fsm #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
            parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)

            (input clk, input[2:0] command, input[2:0] distance, input[1:0]v,
             input direction, input[3:0]train_id, output reg[15:0] four_chars_for_seven_segment);

    wire out_clk, start, is_done;
    // these wires represent platform, 1 means it's full and 0 mean empty
    wire[3:0] platform;
    // the time that counter counts from
    wire[4:0] deadline;
    // west pins
    wire [2:0] west_pins;
    // east pins
    wire [2:0] east_pins;
    // commands from push buttons
    parameter reset = 3'b001;
    parameter arrival = 3'b010;
    parameter departure = 3'b100;
    reg present_state;

    initial begin
        start = 1'b0;
        deadline = 4'b0000;
        platform = 4'b0000;
        present_state = ACTIVE;
    end
   
    freq_devider ufd(
        .clk(clk),
        .out_clk(out_clk)
    );
    timer ut(
        .clk(clk),
        .start(start),
        .deadline(deadline),
        .is_done(is_done)
    );

    always @ (posedge out_clk) begin
        if(command == reset)begin
            start <= 1'b0;
            deadline <= 4'b0000;
            present_state <= ACTIVE;
        end else begin
            if (command == arrival) begin
                
            end
            case(present_state)
                ARRIVAL: begin

                end
                DEPARTURE: begin
                end
                BRAKE: begin
                end
                EMER_ERROR: begin
                end
                EMER_CROSS: begin
                end
            endcase
        end
    end
endmodule