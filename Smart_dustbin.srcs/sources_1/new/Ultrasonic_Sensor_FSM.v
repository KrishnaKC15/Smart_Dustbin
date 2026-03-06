module Ultrasonic_Sensor_FSM (
    input wire clk,             // System Clock (e.g., 50 MHz)
    input wire rst,
    input wire echo,            // HC-SR04 Echo pin
    output reg trig,            // HC-SR04 Trigger pin
    output wire detection_out,  // HIGH if object is within threshold
    input wire [15:0] threshold_count // ToF count that corresponds to max detection distance
);
    
    // --- State Definitions ---
    localparam [2:0] 
        S_IDLE      = 3'b000, // Waiting to start a measurement
        S_TRIGGER   = 3'b001, // Generating 10us trigger pulse
        S_WAIT_ECHO = 3'b010, // Waiting for Echo to go HIGH
        S_MEASURE   = 3'b011, // Measuring Echo pulse width (Time of Flight)
        S_WAIT_250MS = 3'b100; // Waiting for 250ms to ensure pulses don't overlap

    reg [2:0] state = S_IDLE;
    
    // --- Counters ---
    reg [11:0] trig_counter = 12'd0;    // Counter for 10us trigger pulse
    reg [25:0] tof_counter = 26'd0;     // Counter for Time-of-Flight (Echo pulse width)
    reg [26:0] wait_counter = 27'd0;    // Counter for 250ms delay
    
    // --- Parameters (Adjust for 50 MHz Clock) ---
    // 10 us pulse: 50 MHz * 10 us = 500 cycles
    localparam C_TRIG_CYCLES = 12'd500; 
    // 250 ms delay: 50 MHz * 250 ms = 12,500,000 cycles
    localparam C_WAIT_CYCLES = 27'd12500000; 


    // --- FSM Logic ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_IDLE;
            trig <= 1'b0;
            trig_counter <= 12'd0;
            tof_counter <= 26'd0;
            wait_counter <= 27'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    trig <= 1'b0;
                    tof_counter <= 26'd0;
                    wait_counter <= 27'd0;
                    // Start a measurement
                    state <= S_TRIGGER; 
                end

                S_TRIGGER: begin
                    trig <= 1'b1;
                    if (trig_counter < C_TRIG_CYCLES) begin
                        trig_counter <= trig_counter + 1'b1;
                    end else begin
                        trig <= 1'b0;
                        trig_counter <= 12'd0;
                        state <= S_WAIT_ECHO;
                    end
                end

                S_WAIT_ECHO: begin
                    if (echo == 1'b1) begin
                        state <= S_MEASURE;
                    end 
                    // Add a timeout if the Echo never comes back (optional but recommended)
                end

                S_MEASURE: begin
                    if (echo == 1'b1) begin
                        // Echo is HIGH, count the Time of Flight
                        tof_counter <= tof_counter + 1'b1; 
                    end else begin
                        // Echo is LOW, measurement complete
                        state <= S_WAIT_250MS;
                    end
                end

                S_WAIT_250MS: begin
                    // Hold here for 250ms to ensure the sensor re-arms
                    if (wait_counter < C_WAIT_CYCLES) begin
                        wait_counter <= wait_counter + 1'b1;
                    end else begin
                        state <= S_IDLE; // Start the next measurement cycle
                    end
                end
                
                default: state <= S_IDLE;
            endcase
        end
    end
    
    // --- Detection Logic (Combinational) ---
    // Object detected if the Time of Flight is less than the threshold
    assign detection_out = (tof_counter > 26'd0) && (tof_counter < {10'b0, threshold_count});

endmodule // Ultrasonic_Sensor_FSM