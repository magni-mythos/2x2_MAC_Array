`timescale 1ns / 1ps

module mac_array_2x2 (
    input  wire               clk,
    input  wire               reset,
    input  wire               clear_acc,
    // Left edge inputs (Rows of Matrix A)
    input  wire signed [7:0]  a_row0,
    input  wire signed [7:0]  a_row1,
    // Top edge inputs (Columns of Matrix B)
    input  wire signed [7:0]  b_col0,
    input  wire signed [7:0]  b_col1,
    // 2x2 Accumulated Results (Matrix C = A * B)
    output wire signed [15:0] c_00,
    output wire signed [15:0] c_01,
    output wire signed [15:0] c_10,
    output wire signed [15:0] c_11
);
// Internal horizontal wires (A passing left-to-right)
    wire signed [7:0] a_00_to_01;
    wire signed [7:0] a_10_to_11;
// Internal vertical wires (B passing top-to-bottom)
    wire signed [7:0] b_00_to_10;
    wire signed [7:0] b_01_to_11;
// Top-Left Cell (0,0)
    mac_cell cell_00 (
        clk, reset, clear_acc,
        a_row0, b_col0,
        a_00_to_01, b_00_to_10,
        c_00
    );
// Top-Right Cell (0,1)
    mac_cell cell_01 (
        clk, reset, clear_acc,
        a_00_to_01, b_col1,
        , b_01_to_11, // Empty comma leaves a_out unconnected at right boundary
        c_01
    );
// Bottom-Left Cell (1,0)
    mac_cell cell_10 (
        clk, reset, clear_acc,
        a_row1, b_00_to_10,
        a_10_to_11, , // Empty comma leaves b_out unconnected at bottom boundary
        c_10
    );
// Bottom-Right Cell (1,1)
    mac_cell cell_11 (
        clk, reset, clear_acc,
        a_10_to_11, b_01_to_11,
        , ,           // Empty commas leave both a_out and b_out unconnected
        c_11
    );
endmodule
