module smart_dustbin (
    input wire CLK_50MHZ,       // System Clock (e.g., 50 MHz for Xilinx boards)
    input wire RESET,           // Asynchronous Reset
    
    // Ultrasonic Sensor I/O
    output wire TRIG,           // Output to HC-SR04 Trigger pin
    input wire ECHO,            // Input from HC-SR04 Echo pin
    
    // Servo Motor I/O
    output wire SERVO_PWM       // Output to Servo Signal pin
);

    // --- Signals for Module Interconnection ---
    // Signal from the Ultrasonic module indicating detection
    wire detection_flag;
    
    // Signal to the Servo module commanding the pulse width (angle)
    reg [15:0] servo_pulse_width; 
    // This value represents the clock cycles for the pulse width (e.g., 1ms or 1.5ms)

    // --- Parameters (Adjust based on your 50MHz Clock) ---
    // Example: Pulse width counts for 50 MHz clock
    // 1 ms (0 deg) pulse: 50 MHz * 1ms = 50,000 cycles
    // 1.5 ms (90 deg) pulse: 50 MHz * 1.5ms = 75,000 cycles
    localparam C_HOME_PULSE = 16'd50000;  // 1.0 ms pulse (0 degrees)
    localparam C_ROTATE_PULSE = 16'd75000;  // 1.5 ms pulse (90 degrees)
    localparam C_DISTANCE_THRESHOLD = 16'd5000; // Example ToF count threshold (adjust for distance)


    // --- 1. Ultrasonic Sensor Instance ---
    Ultrasonic_Sensor_FSM US_Inst (
        .clk(CLK_50MHZ),
        .rst(RESET),
        .echo(ECHO),
        .trig(TRIG),
        .detection_out(detection_flag), // Output: HIGH if an object is detected
        .threshold_count(C_DISTANCE_THRESHOLD)
    );

    // --- 2. Servo PWM Controller Instance ---
    Servo_PWM_Generator PWM_Inst (
        .clk(CLK_50MHZ),
        .reset(RESET),
        .pulse_width_in(servo_pulse_width), // Input: desired pulse width count
        .pwm_out(SERVO_PWM)
    );

    // --- 3. Main Control Logic (Behavioral) ---
    always @(posedge CLK_50MHZ or posedge RESET) begin
        if (RESET) begin
            servo_pulse_width <= C_HOME_PULSE; // Default to home position
        end else begin
            // If object is detected, rotate the servo to 90 degrees
            if (detection_flag == 1'b1) begin
                servo_pulse_width <= C_ROTATE_PULSE;
            end 
            // If no object is detected, return the servo to the home position
            else begin
                servo_pulse_width <= C_HOME_PULSE;
            end
        end
    end

endmodule // top_controller