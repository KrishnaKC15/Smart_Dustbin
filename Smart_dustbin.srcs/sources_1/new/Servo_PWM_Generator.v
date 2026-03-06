module Servo_PWM_Generator (
    input wire clk,             // System Clock (e.g., 50 MHz)
    input wire reset,
    input wire [15:0] pulse_width_in, // Target pulse width (in clock cycles)
    output reg pwm_out          // PWM signal to the servo
);

    // --- Parameters (Adjust based on your 50MHz Clock) ---
    // Period T = 20 ms (50 Hz)
    // Total Cycles = 50 MHz * 20 ms = 1,000,000 cycles
    localparam C_PWM_PERIOD_CYCLES = 20'd1000000; 

    // Counter to track the 20ms period
    reg [19:0] pwm_counter = 20'd0;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pwm_counter <= 20'd0;
            pwm_out <= 1'b0;
        end else begin
            if (pwm_counter == C_PWM_PERIOD_CYCLES - 1) begin
                // End of the 20ms period
                pwm_counter <= 20'd0;
            end else begin
                pwm_counter <= pwm_counter + 1'b1;
            end
            
            // Core PWM Logic: Output HIGH during the pulse duration
            // 
            if (pwm_counter < pulse_width_in) begin
                pwm_out <= 1'b1; // Pulse is HIGH
            end else begin
                pwm_out <= 1'b0; // Pulse is LOW
            end
        end
    end

endmodule // Servo_PWM_Generator