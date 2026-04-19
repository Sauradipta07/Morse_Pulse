`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2024 11:34:16 PM
// Design Name: 
// Module Name: d_ff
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


module d_ff( input wire clk,reset,//slow clock
             input wire d,//button
             output reg q
           );
    always@(posedge clk,posedge reset) begin
        if(reset) begin
            q<=0;
        end else begin
            q<=d;
        end
    end
endmodule
