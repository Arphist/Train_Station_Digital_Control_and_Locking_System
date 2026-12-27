// The finite state machine

module fsm #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
            parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)

            (input clk, input[2:0] command, input[2:0] distance, input[1:0]speed_k, input train_type,
             input direction, input[3:0]train_id, output reg[15:0] four_chars_for_seven_segment);
             // I assumed that train_type will be given to the module, train_type = 0 -> ordinary and 1 -> aids_express

    wire out_clk, start, is_done;
    // time calculated for braking
    wire[9:0] t;
    wire is_negative;
    // these wires represent train IDs in platforms, platform[3:0] -> platform 1, platform[7:4] -> platfrom 2, ...
    wire[15:0] platform;
    // a batch of wires to represent selected platform for four_chars_for_seven_segment
    wire[3:0] selected_platform;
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
    braking_time_calculator ubtc (
        .d(distance),
        .k(speed_k),
        .t(t),
        .is_negative(is_negative)
    );
    //module braking_time_calculator(input[2:0] d, input[1:0] k, output [9:0] t,output is_negative);


    always @ (posedge out_clk) begin
        if(command == reset)begin
            start <= 1'b0;
            deadline <= 4'b0000;
            present_state <= ACTIVE;
        end else begin
            if (command == arrival) begin
                // if each one of platform is empty, choose one.
                if (platform[3:0] == 4'b0000) begin
                    platform[3:0] <= train_id;
                    // selected_platform = 1
                    selected_platform = 4'b0001;
                    present_state <= ARRIVAL;
                end else if (platform[7:4] == 4'b0000) begin
                    platform[7:4] <= train_id;
                    // selected_platform = 2
                    selected_platform = 4'b0010;
                    present_state <= ARRIVAL;
                end else if (platform[11:8] == 4'b0000) begin
                    platform[11:8] <= train_id;
                    // selected_platform = 3
                    selected_platform = 4'b0011;
                    present_state <= ARRIVAL;
                end else if (platform[15:12] == 4'b0000) begin
                    platform[15:12] <= train_id;
                    // selected_platform = 4
                    selected_platform = 4'b0100;
                    present_state <= ARRIVAL;
                // else we should decide based on the train type.
                end else if (train_type)begin
                    present_state <= EMER_CROSS;
                // if the train is ordinary, we will decide based on the condition of its braking,
                // if the train can brake before reaching to station (t>0) so it will stop, and else
                // it will choose the emergency line (t<0).
                end else begin
                    if(is_negative) begin
                        present_state <= EMER_ERROR;
                    end
                    else begin
                        present_state <= BRAKE;
                    end
                end
            end
            case(present_state)
                ARRIVAL: begin
                    // in ARRIVAL we assign the output for 10s
                    // A = 1010, P = 1100
                    // deadline = 10s
                    deadline <= 4'b1010;
                    start <= 1
                    four_chars_for_seven_segment[15:12] <= 4'b1010;
                    four_chars_for_seven_segment[11:8] <= train_id;
                    four_chars_for_seven_segment[7:4] <= 4'b1100;
                    four_chars_for_seven_segment[3:0] <= selected_platform;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                    end
                end
                DEPARTURE: begin
                end
                BRAKE: begin
                    // in BRAKE we assign the ouput
                end
                EMER_ERROR: begin
                end
                EMER_CROSS: begin
                end
            endcase
        end
    end
endmodule