# --- 1. Clock and Reset (Keeping original assignments, assuming they are correct for the fixed FPGA pins) ---
# Assign the main system clock pin (F14 is assumed to be the correct internal clock pin)
set_property PACKAGE_PIN F14 [get_ports CLK_50MHZ]
set_property IOSTANDARD LVCMOS33 [get_ports CLK_50MHZ]
create_clock -period 20.000 -name sys_clk_pin [get_ports CLK_50MHZ] # 50MHz clock (20ns period)

# Assign a button for Reset (J2 is assumed to be the correct internal button pin)
set_property PACKAGE_PIN J2 [get_ports RESET]
set_property IOSTANDARD LVCMOS33 [get_ports RESET]

# ------------------------------------------------------------------------------------------------------

# --- 2. Ultrasonic Sensor (HC-SR04) Pins ---
# Assign TRIG (Output) and ECHO (Input) to pins on Pmod A

# TRIG (Output from FPGA) - Using Pmod A, Pin 1 (A14)
set_property PACKAGE_PIN A14 [get_ports TRIG]
set_property IOSTANDARD LVCMOS33 [get_ports TRIG]

# ECHO (Input to FPGA) - Using Pmod A, Pin 2 (B14)
set_property PACKAGE_PIN B14 [get_ports ECHO]
set_property IOSTANDARD LVCMOS33 [get_ports ECHO]

# **WARNING:** If the HC-SR04 uses 5V logic, you must use a level shifter/voltage divider
# on the ECHO pin to protect your FPGA (typically 3.3V).

# ------------------------------------------------------------------------------------------------------

# --- 3. Servo Motor (PWM Output) Pin ---
# Assign SERVO_PWM (Output) to a pin on Pmod B

# SERVO_PWM (Output) - Using Pmod B, Pin 1 (A16)
set_property PACKAGE_PIN A16 [get_ports SERVO_PWM]
set_property IOSTANDARD LVCMOS33 [get_ports SERVO_PWM]

# Note: Remember to connect the servo's power (VCC) and ground (GND) separately,
# and ensure the external power supply's GND is tied to the FPGA's GND.