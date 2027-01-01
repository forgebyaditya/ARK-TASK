// Task 1, Option B: synchronous seat-belt warning FSM.
// The timeout is five clock edges spent in LED_WARNING.
module seatbelt_warning (
    input wire clk, reset, ignition, belt_fastened, vehicle_moving,
    output wire warning_led, buzzer
);
    localparam [1:0] IDLE = 2'd0, LED_WARNING = 2'd1, LED_AND_BUZZER = 2'd2;
    reg [1:0] state;
    reg [2:0] timer;

    // Moore outputs depend only on the registered state.
    assign warning_led = (state == LED_WARNING) || (state == LED_AND_BUZZER);
    assign buzzer = (state == LED_AND_BUZZER);

    // Inputs are sampled on rising clock edges; reset is synchronous.
    always @(posedge clk) begin
        if (reset || !ignition || belt_fastened) begin
            state <= IDLE;
            timer <= 3'd0;
        end else begin
            case (state)
                IDLE: begin
                    timer <= 3'd0;
                    if (vehicle_moving) state <= LED_AND_BUZZER;
                    else state <= LED_WARNING;
                end
                LED_WARNING: begin
                    if (vehicle_moving || timer == 3'd4) begin
                        state <= LED_AND_BUZZER;
                        timer <= 3'd0;
                    end else begin
                        timer <= timer + 3'd1;
                    end
                end
                LED_AND_BUZZER: begin
                    state <= LED_AND_BUZZER;
                    timer <= 3'd0;
                end
                default: begin
                    state <= IDLE;
                    timer <= 3'd0;
                end
            endcase
        end
    end
endmodule
