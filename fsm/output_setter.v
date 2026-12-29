// This module sets FSM outputs based on state of the machine.

module set_outputs #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
                    parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)

                    (input clk, input[2:0] present_state, input[3:0] train_id, input[9:0] t,
                    input[3:0] bcd_hundreds, input[3:0] bcd_tens, input[3:0] bcd_ones,
                    input[3:0] selected_platform, input direction, input direction_not, input[15:0] platform,
                    output reg[16:0] four_chars_for_seven_segment,output reg[8:0] led);

        wire error_phase;

        error_display_toggle u_error_toggle (
            .clk(out_clk),
            // the enable is one bit it's 1 if we are in state: EMER-ERROR.
            .enable(present_state == EMER_ERROR),
            .phase(error_phase)
        );

        // Initiallizing the outputs of the segments:
        initial begin
            four_chars_for_seven_segment = {
                1'b0, 4'b1111,
                4'b1111,
                4'b1111,
                4'b1111
            };

            led = 9'b000000000;
        end

        always @ (posedge clk) begin
            case(present_state)
                ACTIVE: begin
                    // // in ACTIVE the outputs show the train_ids in platform.

                    four_chars_for_seven_segment[16:12] <= {1'b0,platform[3:0]};
                    four_chars_for_seven_segment[11:8] <= platform[7:4];
                    four_chars_for_seven_segment[7:4] <= platform[11:8];
                    four_chars_for_seven_segment[3:0] <= platform[15:12];
                    // all LEDs turns off:
                    led <= {9{1'b0}};
                end
                ARRIVAL: begin
                    // in ARRIVAL we assign the output for 10s
                    // A = 1010, P = 1100
                    // deadline = 10s
                    four_chars_for_seven_segment[16:12] <= 5'b01010;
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
                end
                DEPARTURE: begin
                    // in DEPARTURE we assign the output for 10s
                    // d = 1111, P = 1100
                    // deadline = 10s

                    four_chars_for_seven_segment[16:12] <= 5'b01111;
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
                end
                BRAKE: begin
                    // in BRAKE we assign the ouput for 5s
                    // E = 1011
                    
                    four_chars_for_seven_segment[16:12] <= 5'b01011;
                    four_chars_for_seven_segment[11:8] <= bcd_hundreds;
                    four_chars_for_seven_segment[7:4] <= bcd_tens;
                    four_chars_for_seven_segment[3:0] <= bcd_ones;
                end
                EMER_ERROR: begin
                    // in this state we show E--E and blank-Err oscillating (1s) for 20s
                    // E = 1011, blank(LEDs off) = 11111, - = 1110, r = 1101
                    EMER_ERROR: begin
                        if (error_phase == 1'b0) begin
                            // Display Err
                            four_chars_for_seven_segment[16:12] <= 5'b11111 ;
                            four_chars_for_seven_segment[11:8] <= 4'b1011;
                            four_chars_for_seven_segment[7:4] <= 4'b1101;
                            four_chars_for_seven_segment[3:0] <= 4'b1101;
                        end
                        else begin
                            // Display E--E
                            four_chars_for_seven_segment[16:12] <= 5'b01011 ;
                            four_chars_for_seven_segment[11:8] <= 4'1110;
                            four_chars_for_seven_segment[7:4] <= 4'1110;
                            four_chars_for_seven_segment[3:0] <= 4'b1011;
                        end
                    end
                    
                    //setting LED output
                    // w0=1 - e0=1
                    // However there is an Error here so the last LED is turned on.
                    led <= {6'b000000,1'b1,1'b1,1'b1};
                end
                EMER_CROSS: begin
                    // in this state output is E--E for 20s
                
                    // E = 1011, - = 1110
                    four_chars_for_seven_segment[16:12] <= 5'b01011;
                    four_chars_for_seven_segment[11:8] <= 4'b1110;
                    four_chars_for_seven_segment[7:4] <= 4'b1110;
                    four_chars_for_seven_segment[3:0] <= 4'b1011;
                    //setting LED output
                    // w0=1 - e0=1
                    // and there is NO Error here so the last LED is turned off.
                    led <= {6'b000000,1'b1,1'b1,1'b0};
                    // default branch is needed for safety and it's just like initialling.
                end default: begin
                    four_chars_for_seven_segment <= {
                        5'b00000,
                        4'b0000,
                        4'b0000,
                        4'b0000
                    };

                    led <= 9'b000000000;
                end
            endcase
        end
endmodule