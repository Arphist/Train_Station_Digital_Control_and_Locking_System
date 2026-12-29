// The finite state machine

module fsm #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
            parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)
            // the entire FSM uses fpga clk.
            (input clk, input[2:0] command, input[2:0] distance, input[1:0]speed_k, input train_type,
             input direction, input[3:0]train_id, output wire[16:0] four_chars_for_seven_segment,output wire[8:0] led);
             // I assumed that train_type will be given to the module, train_type = 0 -> ordinary and 1 -> aids_express
             // for directions: 0 means west and 1 means east

    //TODO: fsm should have a module that takes output numbers and turns them into seven-segements and also another one that scans these segments one by one from left to right.

    // direction_not: we will gonna need it in showing output LED direction:
    wire direction_not;
    not n0(direction_not,direction_reg);

    // 'start' and 'is_done' are for the display timer
    reg start;
    wire is_done;

    // this is a one Hz clk just for the timer
    wire out_clk;

    // time calculated for braking. 'is_nagative' informs if it's negative.
    wire[9:0] t;
    wire is_negative;

    // these wires represent train IDs in platforms, platform[3:0] -> platform 1, platform[7:4] -> platfrom 2, ...
    reg[15:0] platform;

    // a batch of wires to represent selected platform for four_chars_for_seven_segment
    reg[3:0] selected_platform;

    // the time that counter counts from
    reg[4:0] deadline;

    // commands from push buttons
    parameter reset = 3'b001;
    parameter arrival = 3'b010;
    parameter departure = 3'b100;
    reg[2:0] present_state;

    // these are used for 'binary_to_bcd' module:
    wire [3:0] bcd_thousands;
    wire [3:0] bcd_hundreds;
    wire [3:0] bcd_tens;
    wire [3:0] bcd_ones;

    // Trains arrive to the stations and a timer will start, when the deadline ends the train is able to departue,
    // otherwise the fsm will deny its departure.
    // The time that each train must stay at min (arbitrary, by my decision):
    // Train_id: 1 - Time: 10s
    // Train_id: 2 - Time: 5s
    // Train_id: 3 - Time: 7s
    // Train_id: 4 - Time: 15s
    // Train_id: 5 - Time: 3s
    // Train_id: 6 - Time: 10s
    // Train_id: 7 - Time: 8s
    // Train_id: 8 - Time: 6s
    // Train_id: 9 - Time: 4s
    
    // train_ids start from 1 to 9.
    reg [9:1] timer_start;
    reg [4:0] train_deadline [1:9];
    wire [9:1] timer_done;

    // We need to have Moore-style machine and also we want the machine to work with the given inputs
    // in ACTIVE state, so the upcoming inputs won't disturb machine operation.
    // Hence we need to STORE inputs using declaring them as regs. 

    // These registers store the input values when a valid command is accepted
    // in the ACTIVE state. By using clocked assignments, the accepted values
    // are captured on the rising edge of the FPGA clock and remain unchanged
    // until they are explicitly updated by another accepted command.

    // This prevents changes in external inputs during an ongoing operation
    // from affecting the FSM's behavior. These registers are inferred as
    // flip-flops during synthesis, so no separate register modules are needed.
    
    // They also help implement a Moore-style FSM with registered input data,
    // ensuring that the FSM operates using internally stored values rather
    // than continuously depending on external inputs.

    // Here are some inputs which need to be stored:
    reg [3:0] train_id_reg;
    reg       direction_reg;
    reg [1:0] speed_k_reg;
    reg [2:0] distance_reg;

    // since they're not direct inputs we can initialize them.
    initial begin
    train_id_reg = 4'b0000;
    direction_reg = 1'b0;
    speed_k_reg = 2'b00;
    distance_reg = 3'b000;
    end

    initial begin
        start = 1'b0;
        deadline = 5'b00000;
        platform = {16{1'b0}};
        present_state = ACTIVE;
    end

    initial begin
        timer_start = 9'b0;

        train_deadline[1] = 5'd10;
        train_deadline[2] = 5'd5;
        train_deadline[3] = 5'd7;
        train_deadline[4] = 5'd15;
        train_deadline[5] = 5'd3;
        train_deadline[6] = 5'd10;
        train_deadline[7] = 5'd8;
        train_deadline[8] = 5'd6;
        train_deadline[9] = 5'd4;
    end

    freq_devider ufd(
        .clk(clk),
        .out_clk(out_clk)
    );
    // we pass the one Hz clk to timer to use it. so it becomes one-second-enabled.
    timer timer_for_displaying(
        .clk(out_clk),
        .start(start),
        .deadline(deadline),
        .is_done(is_done)
    );
    // timers for platform departure control, we need 9 timers since we have 9 train_ids:
    // each train has a single timer for itself.
    timer ut1 (
        .clk(out_clk),
        .start(timer_start[1]),
        .deadline(train_deadline[1]),
        .is_done(timer_done[1])
    );

    timer ut2 (
        .clk(out_clk),
        .start(timer_start[2]),
        .deadline(train_deadline[2]),
        .is_done(timer_done[2])
    );

    timer ut3 (
        .clk(out_clk),
        .start(timer_start[3]),
        .deadline(train_deadline[3]),
        .is_done(timer_done[3])
    );

    timer ut4 (
        .clk(out_clk),
        .start(timer_start[4]),
        .deadline(train_deadline[4]),
        .is_done(timer_done[4])
    );

    timer ut5 (
        .clk(out_clk),
        .start(timer_start[5]),
        .deadline(train_deadline[5]),
        .is_done(timer_done[5])
    );

    timer ut6 (
        .clk(out_clk),
        .start(timer_start[6]),
        .deadline(train_deadline[6]),
        .is_done(timer_done[6])
    );

    timer ut7 (
        .clk(out_clk),
        .start(timer_start[7]),
        .deadline(train_deadline[7]),
        .is_done(timer_done[7])
    );

    timer ut8 (
        .clk(out_clk),
        .start(timer_start[8]),
        .deadline(train_deadline[8]),
        .is_done(timer_done[8])
    );

    timer ut9 (
        .clk(out_clk),
        .start(timer_start[9]),
        .deadline(train_deadline[9]),
        .is_done(timer_done[9])
    );

    braking_time_calculator ubtc (
        .d(distance_reg),
        .k(speed_k_reg),
        .t(t),
        .is_negative(is_negative)
    );
    // parameters are passed before instance-name, we share fsm and output_setter parameters
    set_outputs #(
        .ACTIVE(ACTIVE),
        .ARRIVAL(ARRIVAL),
        .DEPARTURE(DEPARTURE),
        .BRAKE(BRAKE),
        .EMER_CROSS(EMER_CROSS),
        .EMER_ERROR(EMER_ERROR)
    ) uso (
        .clk(clk),
        .out_clk(out_clk),
        .platform(platform),
        .present_state(present_state),
        .train_id(train_id_reg),
        .t(t),
        .selected_platform(selected_platform),
        .direction(direction_reg),
        .direction_not(direction_not),
        .bcd_hundreds(bcd_hundreds),
        .bcd_tens(bcd_tens),
        .bcd_ones(bcd_ones),
        .four_chars_for_seven_segment(four_chars_for_seven_segment),
        .led(led)
    );
    binary_to_bcd ubcd (
    .binary(t),
    .thousands(bcd_thousands),
    .hundreds(bcd_hundreds),
    .tens(bcd_tens),
    .ones(bcd_ones)
    );

    always @ (posedge clk) begin
        if(command == reset)begin
            start <= 1'b0;
            deadline <= 5'b00000;
            platform <= {16{1'b0}};
            present_state <= ACTIVE;
        end else begin
            // Checking if the state is ACTIVE to ensure that the FSM is not processing and now is in its idle (ACTIVE-state)
            if (command == arrival && present_state== ACTIVE) begin
                // when we are shifting to ARRIVAL state we need to update following variables.
                train_id_reg <= train_id;
                direction_reg <= direction;
                speed_k_reg <= speed_k;
                distance_reg <= distance;

                // emergencies always pass through this way.
                if (train_type)begin
                    present_state <= EMER_CROSS;
                // if the train is ordinary, we will decide based on the condition of its braking,
                // if the train can brake before reaching to station (t>0) so it will stop, and else
                // it will choose the emergency line (t<0).
                end
                // if each one of platform is empty, choose one for non-emergency.
                else if (platform[3:0] == 4'b0000) begin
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
                
                end else begin
                    if(is_negative) begin
                        present_state <= EMER_ERROR;
                    end
                    else begin
                        present_state <= BRAKE;
                    end
                end
                
            end else if (command == departure && present_state == ACTIVE) begin
                // once the train_keeper timer over, the train is able to leave
                // in command == departure we ain't given the selected_platform, we're just given the train_id wich is departing.

                // when departing the only variables being updated are train_id and direction
                train_id_reg <= train_id;
                direction_reg <= direction;
                    if (timer_done[train_id]) begin
                        timer_start[train_id] <= 1'b0;
                        present_state <= DEPARTURE;
                    end
            end
            case(present_state)
                ARRIVAL: begin
                    // in ARRIVAL we assign the output for 10s
                    // A = 1010, P = 1100
                    // deadline = 10s
                    deadline <= 5'b01010;
                    start <= 1;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 5'b00000;
                        selected_platform <= 4'b0000;
                        present_state <= ACTIVE;

                        // now when the train arrives completely, we should start the timer for the train in the selected_platform to wait:
                        timer_start[train_id_reg] <= 1'b1;
                    end
                end
                DEPARTURE: begin
                    // in DEPARTURE we assign the output for 10s
                    // d = 1111, P = 1100
                    // deadline = 10s

                    start <= 1;
                    deadline <= 5'b01010;

                    // searchin to find the platform which the train locates in to select it.
                    if      (platform[3:0] == train_id_reg) begin selected_platform <= platform[3:0]; end
                    else if (platform[7:4] == train_id_reg) begin selected_platform <= platform[7:4]; end
                    else if (platform[11:8] == train_id_reg) begin selected_platform <= platform[11:8]; end
                    else if (platform[15:12] == train_id_reg) begin selected_platform <= platform[15:12]; end

                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 5'b00000;
                        selected_platform <= 4'b0000;
                        present_state <= ACTIVE;

                    // Search for the platform and after departure empty it.
                    if      (platform[3:0] == train_id_reg) begin platform[3:0] <= 4'b0000; end
                    else if (platform[7:4] == train_id_reg) begin platform[7:4] <= 4'b0000; end
                    else if (platform[11:8] == train_id_reg) begin platform[11:8] <= 4'b0000; end
                    else if (platform[15:12] == train_id_reg) begin platform[15:12] <= 4'b0000; end

                    end
                end
                BRAKE: begin
                    // in BRAKE we assign the output for 5s
                    // E = 1011
                    deadline <= 5'b00101;
                    start <= 1;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 5'b00000;
                        selected_platform <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                EMER_ERROR: begin
                    deadline <= 5'b10100;
                    start <= 1;
                    if (is_done == 1) begin
                        start <= 0;
                        deadline <= 5'b00000;
                        selected_platform <= 4'b0000;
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
                        deadline <= 5'b00000;
                        selected_platform <= 4'b0000;
                        present_state <= ACTIVE;
                    end
                end
                // default branch is needed for safety and it's just like initialling.
                default: begin
                    present_state <= ACTIVE;
                    start <= 1'b0;
                    deadline <= 5'b00000;
                    selected_platform <= 4'b0000;
                end
            endcase
        end
    end
endmodule