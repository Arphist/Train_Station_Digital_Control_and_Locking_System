// This module sets FSM outputs based on state of the machine.

module set_outputs #(parameter ACTIVE = 3'b000, parameter ARRIVAL = 3'b001, parameter DEPARTURE = 3'b010,
                    parameter BRAKE = 3'b011, parameter EMER_ERROR = 3'b100, parameter EMER_CROSS = 3'b101)

                    (input out_clk, input[2:0] present_state, input[3:0] train_id,
                    input[3:0] selected_platform, input direction, input direction_not, 
                    output reg[16:0] four_chars_for_seven_segment,output reg[8:0] led);


        always @ (posedge out_clk) begin
            case(present_state)
                ACTIVE:
                    // // in ACTIVE the outputs show the train_ids in platform.
                    // // TODO: the system must remember which trains are inside the platform.
                    // four_chars_for_seven_segment[16:12] <= 5'b01010;
                    // four_chars_for_seven_segment[11:8] <= train_id;
                    // four_chars_for_seven_segment[7:4] <= 4'b1100;
                    // four_chars_for_seven_segment[3:0] <= selected_platform;
                    // all LEDs turns off:
                    led <= {8{1'b0}};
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
                    
                    // TODO: for instance we get t = 11001, how do i know that 11001 represents 25 to show it in LED?
                    four_chars_for_seven_segment[16:12] <= 5'b01011;
                    four_chars_for_seven_segment[11:8] <= ;
                    four_chars_for_seven_segment[7:4] <= ;
                    four_chars_for_seven_segment[3:0] <= ;
                end
                EMER_ERROR: begin
                    // in this state we show E--E and none-Err oscillating (1s) for 20s
                    // TODO: do we need another timer to represent the sense of oscillating?
                    // E = 1011, non(LEDs off) = 10000, - = 1110, r = 1101
                    
                    four_chars_for_seven_segment[16:12] <= 5'b10000 ;
                    four_chars_for_seven_segment[11:8] <= 4'b1011;
                    four_chars_for_seven_segment[7:4] <= 4'b1101;
                    four_chars_for_seven_segment[3:0] <= 4'b1101;
                    //setting LED output
                    // w0=1 - e0=1
                    //TODO: but there is no place for w0 and e0 in LED output so I will set all pins to zero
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
                    //TODO: but there is no place for w0 and e0 in LED output so I will set all pins to zero
                    // and there is NO Error here so the last LED is turned off.
                    led <= {6'b000000,1'b1,1'b1,1'b0};
                end
            endcase
        end
endmodule