//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2024 11:37:20 PM
// Design Name: 
// Module Name: btfxn
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module bfxn(input wire clk,reset,
            input wire dot,
            input wire dash,
            input wire enter,
            output reg[6:0]segments,
            output reg [3:0] sel,
            output reg dot_pressed, dash_pressed, enter_pressed,
            output reg pwm_led  // LED for user input indication
    );
    // debounce for dot, dash, and enter buttons
    wire dot_button, dash_button, enter_button;
    reg [6:0] segments1, segments2;
    reg toggle;
    reg dot_reg;
    reg dash_reg;
    reg enter_reg;
    reg [27:0] pwm_counter;  // Counter for LED blink timing
    wire pwm_state;           // PWM state for LED
    reg led_active;          // Indicates if LED should blink
    reg [27:0] led_duration; // Blink duration

    debouncer dot_deb(.clk(clk), 
                            .reset(reset), 
                            .pb(dot),
                            .button(dot_button));
                            
    debouncer dash_deb(.clk(clk), 
                             .reset(reset), 
                             .pb(dash), 
                             .button(dash_button));
                             
    debouncer enter_deb(.clk(clk), 
                              .reset(reset),
                              .pb(enter), 
                              .button(enter_button));
        
    // morse code patterns for A-Z in binary emory array type
    reg [7:0] morse_codes [0:25];
    reg [7:0] input_sequence;      // stores the dot and dash sequence
    reg [20:0]count;
        
        always @(posedge clk,posedge reset) begin
            if(reset) begin
                count<=0;
            end else begin
            if(count[20]==1) begin
                count<=0;
            end else
                count<=count+1;
            end
        end   
    // Morse codes encodings for A-Z
    always @*
        begin
        morse_codes[0] = 8'b00_00_01_11;  //  A: .-
        morse_codes[1] = 8'b11_01_01_01;  //  B: -...
        morse_codes[2] = 8'b11_01_11_01;  //  C: -.-.
        morse_codes[3] = 8'b00_11_01_01;  //  D: -..
        morse_codes[4] = 8'b00_00_00_01;  //  E: .
        morse_codes[5] = 8'b01_01_11_01;  //  F: ..-.
        morse_codes[6] = 8'b00_11_11_01;  //  G: --.
        morse_codes[7] = 8'b01_01_01_01;  //  H: ....
        morse_codes[8] = 8'b0000_01_01;  //  I: ..
        morse_codes[9] = 8'b01_11_11_11;  //  J: .---
        morse_codes[10] = 8'b00_11_01_11; //  K: -.- 
        morse_codes[11] = 8'b01_11_01_01; //  L: .-..
        morse_codes[12] = 8'b0000_11_11; // M: --
        morse_codes[13] = 8'b0000_11_01; //  N: -.
        morse_codes[14] = 8'b00_11_11_11; //  O: ---
        morse_codes[15] = 8'b01_11_11_01; //  P: .--.
        morse_codes[16] = 8'b11_11_01_11; //  Q: --.-
        morse_codes[17] = 8'b00_01_11_01; //  R: .-.
        morse_codes[18] = 8'b00_01_01_01; //  S: ...
        morse_codes[19] = 8'b000000_11; //  T: -
        morse_codes[20] = 8'b00_01_01_11; //  U: ..-
        morse_codes[21] = 8'b01_01_01_11; // V: ...-
        morse_codes[22] = 8'b00_01_11_11; //  W: .--
        morse_codes[23] = 8'b11_01_01_11; //  X: -..-
        morse_codes[24] = 8'b11_01_11_11; // Y: -.--
        morse_codes[25] = 8'b11_11_01_01; //  Z: --..
    end
     
   always @(posedge clk) begin
        if (reset) begin
            input_sequence <= 8'b00_00_00_00; // Clear input sequence
            enter_pressed <= 0;
            dot_pressed <= 0;
            dash_pressed <= 0;
            led_active <= 0;
            pwm_led <= 0;
            pwm_counter <= 0;
        end else begin
            dot_pressed <= 0;
            dash_pressed <= 0;
            enter_pressed <= 0;
   
            // If dot button is pressed
            if (dot_button) begin
                led_active <= 1;
                led_duration <=10_000_000;  // Short blink for dot (~100ms)
                pwm_counter <= 0; // Reset counter for blinking
                dot_pressed <= 1;
                dot_reg <= 1'b1;
            end
            if (dot_reg && !dot_button) begin
                input_sequence <= (input_sequence << 2) | 2'b01;   
                dot_reg <= 1'b0;
            end
    
            // If dash button is pressed
            if (dash_button) begin
                led_active <= 1;
                led_duration <= 15_000_000;  // Longer blink for dash (~200ms)
                pwm_counter <= 0; // Reset counter for blinking
                dash_pressed <= 1;
                dash_reg <= 1'b1;
            end
            if (dash_reg && !dash_button) begin
                input_sequence <= (input_sequence << 2) | 2'b11;            
                dash_reg <= 1'b0;
            end
    
            // If enter button is pressed
            if (enter_button) begin
                led_active <= 1;
                led_duration <= 8_000_000;  // Longest blink for enter (~300ms)
                pwm_counter <= 0; // Reset counter for blinking
                enter_pressed <= 1'b1; 
                enter_reg <= 1'b1;
            end
            if (enter_reg && !enter_button) begin
                input_sequence <= 8'b00000000;
                enter_reg <= 0;
            end
    
            // LED Blinking Logic (PWM-like effect)
            if (led_active) begin
                pwm_counter <= pwm_counter + 1;
                if (pwm_counter < (led_duration >> 1)) begin
                    pwm_led <= 1;  // LED ON for half the duration
                end else begin
                    pwm_led <= 0;  // LED OFF for the other half
                end
                
                if (pwm_counter >= led_duration) begin
                    led_active <= 0; // Stop blinking after the duration
                    pwm_led <= 0;
                end
            end
        end
    end

  //Control the 7-segments Display Multiplexing
    always @(posedge count[20]) begin
            toggle <= ~toggle;
            if(toggle) begin
                segments <= segments1;
                sel <= 4'b1110;
            end else begin
                segments <= segments2;
                sel <= 4'b1101;
            end
        end    

    always @ *
    begin
        segments1 = 7'b1111111; // Default value
        segments2 = 7'b1111111; // Default value
        if(enter_button) begin
            case(input_sequence) 
                morse_codes[0]: segments1 = 7'b0001000; //A
                morse_codes[1]: segments1 = 7'b1100000; //B
                morse_codes[2]: segments1 = 7'b0110001; //C
                morse_codes[3]: segments1 = 7'b1000010; //D
                morse_codes[4]: segments1 = 7'b0110000; //E
                morse_codes[5]: segments1 = 7'b0111000; //F
                morse_codes[6]: segments1 = 7'b0100001; //G
                morse_codes[7]: segments1 = 7'b1101000; //H
                morse_codes[8]: segments1 = 7'b1111001; //I
                morse_codes[9]: segments1 = 7'b1000011; //J
                morse_codes[10]: segments1 = 7'b0110001; //K@@
                morse_codes[11]: segments1 = 7'b1110001; //L
                morse_codes[12]: segments1 = 7'b0001001; //M@@
                morse_codes[13]: segments1 = 7'b0001001; //N
                morse_codes[14]: segments1 = 7'b0000001; //O
                morse_codes[15]: segments1 = 7'b0011000; //P
                morse_codes[16]: segments1 = 7'b0001100; //Q
                morse_codes[17]: segments1 = 7'b0111001; //r
                morse_codes[18]: segments1 = 7'b0100100; //S
                morse_codes[19]: segments1 = 7'b1110000; //t
                morse_codes[20]: segments1 = 7'b1000001; //U
                morse_codes[21]: segments1 = 7'b1011100; //V
                morse_codes[22]: segments1 = 7'b1000001; //W@@
                morse_codes[23]: segments1 = 7'b0110001; //X@@
                morse_codes[24]: segments1 = 7'b1000100; //Y
                morse_codes[25]: segments1 = 7'b0010010; //Z
                default: segments1 = 7'b1111111; // 
            endcase
                 
            case(input_sequence)
                morse_codes[10]: segments2 = 7'b1001111; //K@@
                morse_codes[12]: segments2 = 7'b0001001; //M@@
                morse_codes[22]: segments2 = 7'b1000001; //W@@
                morse_codes[23]: segments2 = 7'b0000111; //X@@
                default: segments2 =  7'b1111111;
            endcase
        end
    end
endmodule