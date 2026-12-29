//`timescale 1ns / 1ps

module mac_cell (
    input  wire               clk,
    input  wire               reset,
    input  wire               clear_acc, // Clears accumulator for a new matrix
    input  wire signed [7:0]  a_in,      // Data flowing from Left
    input  wire signed [7:0]  b_in,      // Data flowing from Top
    output reg  signed [7:0]  a_out,     // Data passed to Right neighbor
    output reg  signed [7:0]  b_out,     // Data passed to Bottom neighbor
    output reg  signed [15:0] acc_out    // Stationary accumulated result
);
always @(posedge clk) begin
        if (reset) begin
            a_out   <= 8'b0;
            b_out   <= 8'b0;
            acc_out <= 16'b0;
        end else begin
            // Forward inputs to adjacent MAC cells
            a_out <= a_in;
            b_out <= b_in;
            // Multiply and accumulate
            if (clear_acc)
                acc_out <= a_in * b_in;
            else
                acc_out <= acc_out + (a_in * b_in);
        end
    end
endmodule
