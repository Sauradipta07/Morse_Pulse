`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2024 11:36:01 PM
// Design Name: 
// Module Name: debouncer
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


module debouncer(
    input wire clk,reset,//normal clock
    input wire pb,//push button
    output reg button//output to button
    );
    reg clk_out;
    reg q1;
    
    slow_clock sclk1(.clk(clk),
                       .reset(reset),
                       .clk_out(clk_out));
                       
    d_ff d1(.clk(clk_out),
              .reset(reset),
              .d(pb),
              .q(q1));
              
    d_ff d2(.clk(clk_out),
              .reset(reset),
              .d(q1),
              .q(button));
endmodule
