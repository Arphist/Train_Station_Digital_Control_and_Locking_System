// The finite state machine

module fsm #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
            parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)

            (input clk, input[2:0] command, input[2:0] distance, input[1:0]speed_k, input train_type,
             input direction, input[3:0]train_id, output reg[15:0] four_chars_for_seven_segment,output reg[8:0] led);
             // I assumed that train_type will be given to the module, train_type = 0 -> ordinary and 1 -> aids_express
             // for directions: 0 means west and 1 means east

    //TODO: we should have a module that takes output numbers and turns it into seven-segements and also another one that scans these segments one by one from left to right
    // direction_not: we will gonna need it in showing output LED direction:
    wire direction_not;
    not n0(direction_not,direction);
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
    // Two direction are checked if they are closed or open to cross, 1 means closed and 0 means empty (ready to cross)
    wire [1:0] west_east_closed;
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
        west_east_closed = 2'b00;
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

    always @ (posedge out_clk) begin
        if(command == reset)begin
            start <= 1'b0;
            deadline <= 4'b0000;
            present_state <= ACTIVE;
        end else begin
            //TODO: make a new module for this part (as input takes platform and its outputs are the same array) we set the same array to the platform it self!:
            // we should also take 'present-state' asthe input as well.
            if (command == arrival) begin
                // if each one of platform is empty, choose one.
                if (platform[3:0] == 4'b0000) begin
                    platform[3:0] <= train_id;
                    // selected_platform = 1
                    selected_platform = 4'b0001;
                    // assigning pins: 
                    // left 3-bits: west - right 3-bits: east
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
                    //TODO: make a new module for this part (initialize the outputs all with zero and we send start to it so it makes the output what we set here(pass it)):
                    // when start is 0 it sets all LED and seven segement to zero (seven segement to non) and when start is 1 it set the good value as below
                    //  we may pass the state, train_id, selected_platform, direction, not_direction
                    // in these cases we just set the deadline. I don't know maybe i don't make module for here!

                    // in ARRIVAL we assign the output for 10s
                    // A = 1010, P = 1100
                    // deadline = 10s
                    deadline <= 4'b1010;
                    start <= 1
                    four_chars_for_seven_segment[15:12] <= 4'b1010;
                    four_chars_for_seven_segment[11:8] <= train_id;
                    four_chars_for_seven_segment[7:4] <= 4'b1100;
                    four_chars_for_seven_segment[3:0] <= selected_platform;
                    //setting LED output
                    case(selected_platform)
                    //          w1=0, w2=0, w3=x - e1=0, e2=0, e3=x
                    4'b0001 : led <= {6'b000000,direction_not,direction,1'b0};
                    //          w1=0, w2=1, w3=x - e1=0, e2=1, e3=x
                    4'b0010 : led <= {6'b010010,direction_not,direction,1'b0};
                    //          w1=1, w2=x, w3=0 - e1=1. e2=x, e3=0 
                    4'b0011 : led <= {6'b100100,direction_not,direction,1'b0};
                    //          w1=1, w2=x, w3=1 - e1=1. e2=x, e3=1 
                    4'b0100 : led <= {6'b101101,direction_not,direction,1'b0};
                    endcase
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

                    // if the direction is closed:
                    if (west_east_closed[direction]) begin
                        // TODO DENY IT
                    //          w1=x, w2=x, w3=x - e1=x, e2=x, e3=x
                    // There is an Error! so the last LED is turned on.
                        led <= {6'b000000,direction_not,direction,1'b1};
                        present_state <= ACTIVE;
                    end
                    deadline <= 4'b1010;
                    start <= 1
                    four_chars_for_seven_segment[15:12] <= 4'1111;
                    four_chars_for_seven_segment[11:8] <= train_id;
                    four_chars_for_seven_segment[7:4] <= 4'b1100;
                    four_chars_for_seven_segment[3:0] <= selected_platform;
                    //setting LED output
                    case(selected_platform)
                    //          w1=0, w2=0, w3=x - e1=0, e2=0, e3=x
                    4'b0001 : led <= {6'b000000,direction_not,direction,1'b0};
                            // emptying the platforms:
                            platform[3:0] <= 4b'0000;
                    //          w1=0, w2=1, w3=x - e1=0, e2=1, e3=x
                    4'b0010 : led <= {6'b010010,direction_not,direction,1'b0};
                            // emptying the platforms:
                            platform[7:4] <= 4b'0000;
                    //          w1=1, w2=x, w3=0 - e1=1. e2=x, e3=0 
                    4'b0011 : led <= {6'b100100,direction_not,direction,1'b0};
                            // emptying the platforms:
                            platform[11:8] <= 4b'0000;
                    //          w1=1, w2=x, w3=1 - e1=1. e2=x, e3=1 
                    4'b0100 : led <= {6'b101101,direction_not,direction,1'b0};
                            // emptying the platforms:
                            platform[15:12] <= 4b'0000;
                    endcase
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                // TODO: now the train that had broke behind the station before can come in.
                //       so we are gonna need two storage elements to remember the trains which are
                //       kept behind the station so then they're able to arrive in.
                //       also what if two trains have closed two ends? can the train at the station
                //       depart?
                end
                BRAKE: begin
                    // in BRAKE we assign the ouput for 5s
                    // E = 1011
                    deadline <= 4'0101;
                    start <= 1;
                    // TODO: how to know that 11001 represents 25??
                    four_chars_for_seven_segment[15:12] <= 4'b1011;
                    four_chars_for_seven_segment[11:8] <= ;
                    four_chars_for_seven_segment[7:4] <= ;
                    four_chars_for_seven_segment[3:0] <= ;
                    if (direction) begin
                        west_east_closed[1]<=1'b1; 
                    end else begin
                        west_east_closed[0]<=1'b1; 
                    end
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                EMER_ERROR: begin
                    // in this state we show E--E and none-Err oscillating (1s) for 20s
                    // TODO: do we need another timer to represent the sense of oscillating?
                    // E = 1011, TODO: non(LEDs off) = ????, - = 1110, r = 1101
                    deadline = 5'b10100;
                    start <= 1;
                    // TODO: how to know that 11001 represents 25??
                    four_chars_for_seven_segment[15:12] <= ;
                    four_chars_for_seven_segment[11:8] <= ;
                    four_chars_for_seven_segment[7:4] <= ;
                    four_chars_for_seven_segment[3:0] <= ;
                    //setting LED output
                    // w0=1 - e0=1
                    //TODO: but there is no place for w0 and e0 in LED output so I will set all pins to zero
                    // However there is an Error here so the last LED is turned on.
                    led <= {6'b000000,direction_not,direction,1'b1};
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                EMER_CROSS: begin
                    // in this state output is E--E for 20s
                    deadline = 5'b10100;
                    start <= 1;
                    // E = 1011, - = 1110
                    four_chars_for_seven_segment[15:12] <= 4'b1011;
                    four_chars_for_seven_segment[11:8] <= 4'b1110;
                    four_chars_for_seven_segment[7:4] <= 4'b1110;
                    four_chars_for_seven_segment[3:0] <= 4'b1011;
                    //setting LED output
                    // w0=1 - e0=1
                    //TODO: but there is no place for w0 and e0 in LED output so I will set all pins to zero
                    // and there is NO Error here so the last LED is turned off.
                    led <= {6'b000000,direction_not,direction,1'b0};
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