// The finite state machine

module fsm #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
            parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)

            (input clk, input[2:0] command, input[2:0] distance, input[1:0]speed_k, input train_type,
             input direction, input[3:0]train_id, output reg[16:0] four_chars_for_seven_segment,output reg[8:0] led);
             // I assumed that train_type will be given to the module, train_type = 0 -> ordinary and 1 -> aids_express
             // for directions: 0 means west and 1 means east

    //TODO: we should have a module that takes output numbers and turns it into seven-segements and also another one that scans these segments one by one from left to right

    // direction_not: we will gonna need it in showing output LED direction:
    wire direction_not;
    not n0(direction_not,direction);
    reg out_clk, start;
    wire is_done;
    // time calculated for braking
    wire[9:0] t;
    wire is_negative;
    // these wires represent train IDs in platforms, platform[3:0] -> platform 1, platform[7:4] -> platfrom 2, ...
    wire[15:0] platform;
    // a batch of wires to represent selected platform for four_chars_for_seven_segment
    reg[3:0] selected_platform;
    // the time that counter counts from
    reg[4:0] deadline;
    // west pins
    wire [2:0] west_pins;
    // east pins
    wire [2:0] east_pins;
    // commands from push buttons
    parameter reset = 3'b001;
    parameter arrival = 3'b010;
    parameter departure = 3'b100;
    reg[3:0] present_state;

    initial begin
        start = 1'b0;
        deadline = 4'b0000;
        platform = {16{1'b0}};
        present_state = ACTIVE;
    end
   
    freq_devider ufd(
        .clk(clk),
        .out_clk(out_clk)
    );
    timer ut(
        .clk(out_clk),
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
    set_outputs uso (
        .out_clk(out_clk),
        .present_state(present_state),
        .train_id(train_id),
        .selected_platform(selected_platform),
        .direction(direction),
        .direction_not(direction_not),
        .four_chars_for_seven_segment(four_chars_for_seven_segment),
        .led(led)
    );

    always @ (posedge out_clk) begin
        // TODO: can we take this part into another module?
        if(command == reset)begin
            start <= 1'b0;
            deadline <= 4'b0000;
            platform <= {16{1'b0}};
            present_state <= ACTIVE;
        end else begin
            if (command == arrival && present_state== ACTIVE) begin
                // if each one of platform is empty, choose one.
                if (platform[3:0] == 4'b0000) begin
                    platform[3:0] <= train_id;
                    // selected_platform = 1
                    selected_platform <= 4'b0001;
                    // assigning pins: 
                    // left 3-bits: west - right 3-bits: east
                    present_state <= ARRIVAL;
                end else if (platform[7:4] == 4'b0000) begin
                    platform[7:4] <= train_id;
                    // selected_platform = 2
                    selected_platform <= 4'b0010;
                    present_state <= ARRIVAL;
                end else if (platform[11:8] == 4'b0000) begin
                    platform[11:8] <= train_id;
                    // selected_platform = 3
                    selected_platform <= 4'b0011;
                    present_state <= ARRIVAL;
                end else if (platform[15:12] == 4'b0000) begin
                    platform[15:12] <= train_id;
                    // selected_platform = 4
                    selected_platform <= 4'b0100;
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
            end else if (command == departure && present_state == ACTIVE) begin
                // TODO: the train is ready when the timer which we had set for it reaches the end.
                //  for instance train #5 has to wait for 6s then it's able to leave.
                // case(train_id):
                // 4'b0000: if (ready_depart[0]) present_state <= DEPARTURE;
                // 4'b0001: if (ready_depart[1]) present_state <= DEPARTURE;
                // 4'b0010: if (ready_depart[2]) present_state <= DEPARTURE;
                // 4'b0011: if (ready_depart[3]) present_state <= DEPARTURE;
                // 4'b0100: if (ready_depart[4]) present_state <= DEPARTURE;
                // 4'b0101: if (ready_depart[5]) present_state <= DEPARTURE;
                // 4'b0110: if (ready_depart[6]) present_state <= DEPARTURE;
                // 4'b0111: if (ready_depart[7]) present_state <= DEPARTURE;
                // 4'b1000: if (ready_depart[8]) present_state <= DEPARTURE;
                // 4'b1001: if (ready_depart[9]) present_state <= DEPARTURE;
                // endcase
            end
            case(present_state)
                ARRIVAL: begin
                    //TODO: make a new module for this part (initialize the outputs all with zero and we send start to it so it makes the output what we set here(pass it)):
                    // when start is 0 it sets all LED and seven segement to zero (seven segement to non) and when start is 1 it set the good value as below
                    //  we may pass the state, train_id, selected_platform, direction, direction_not
                    // in these cases we just set the deadline. I don't know maybe i don't make module for here!

                    // in ARRIVAL we assign the output for 10s
                    // A = 1010, P = 1100
                    // deadline = 10s
                    deadline <= 4'b1010;
                    start <= 1;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                DEPARTURE: begin
                    // in DEPARTURE we assign the output for 10s
                    // d = 1111, P = 1100
                    // deadline = 10s

                    case(selected_platform)
                        // emptying the platforms:
                        platform[3:0] <= 4'b0000;
                        // emptying the platforms:
                        platform[7:4] <= 4'b0000;
                        // emptying the platforms:
                        platform[11:8] <= 4'b0000;
                        // emptying the platforms:
                        platform[15:12] <= 4'b0000;
                    endcase
                    start <= 1;
                    deadline <= 4'b1010;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                BRAKE: begin
                    // in BRAKE we assign the ouput for 5s
                    // E = 1011
                    deadline <= 4'0101;
                    start <= 1;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                EMER_ERROR: begin
                    // in this state we show E--E and none-Err oscillating (1s) for 20s
                    // TODO: do we need another timer to represent the sense of oscillating?
                    // E = 1011, non(LEDs off) = 10000, - = 1110, r = 1101
                    deadline <= 5'b10100;
                    start <= 1;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                EMER_CROSS: begin
                    // in this state output is E--E for 20s
                    deadline <= 5'b10100;
                    start <= 1;
                    // E = 1011, - = 1110
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
            endcase
        end
    end
endmodule