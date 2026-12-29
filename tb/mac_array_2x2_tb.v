`timescale 1ns / 1ps

module mac_array_2x2_tb;

    reg               clk;
    reg               reset;
    reg               clear_acc;
    reg  signed [7:0] a_row0, a_row1;
    reg  signed [7:0] b_col0, b_col1;
    wire signed [15:0] c_00, c_01, c_10, c_11;
    // Instantiation by order matching mac_array_2x2 port list
    mac_array_2x2 uut (
        clk, reset, clear_acc,
        a_row0, a_row1,
        b_col0, b_col1,
        c_00, c_01, c_10, c_11
    );
// 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    // Matrix A = [1, 2; 3, 4]
    // Matrix B = [5, 6; 7, 8]
    // Expected C = A * B = [19, 22; 43, 50]
    initial begin
        clk = 0;
        reset = 1;
        clear_acc = 0;
        a_row0 = 0; a_row1 = 0;
        b_col0 = 0; b_col1 = 0;

        #20 reset = 0;

        // Cycle 1: Feed A[0][0] and B[0][0]
        @(negedge clk);
        a_row0 = 8'sd1;  a_row1 = 8'sd0;
        b_col0 = 8'sd5;  b_col1 = 8'sd0;

        // Cycle 2: Feed A[0][1], A[1][0] and B[1][0], B[0][1]
        @(negedge clk);
        a_row0 = 8'sd2;  a_row1 = 8'sd3;
        b_col0 = 8'sd7;  b_col1 = 8'sd6;

        // Cycle 3: Feed A[1][1] and B[1][1]
        @(negedge clk);
        a_row0 = 8'sd0;  a_row1 = 8'sd4;
        b_col0 = 8'sd0;  b_col1 = 8'sd8;

        // Cycle 4: Flush inputs with zeros
        @(negedge clk);
        a_row0 = 8'sd0;  a_row1 = 8'sd0;
        b_col0 = 8'sd0;  b_col1 = 8'sd0;

        // Wait 2 clock cycles for waves to reach cell_11
        repeat(2) @(posedge clk);
        #1;
        $display("Result Matrix C:");
        $display("[%0d, %0d]", c_00, c_01); // Expected: [19, 22]
        $display("[%0d, %0d]", c_10, c_11); // Expected: [43, 50]
        $finish;
    end

endmodule

