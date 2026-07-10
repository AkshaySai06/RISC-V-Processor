`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.10.2025 19:09:41
// Design Name: 
// Module Name: RISC_Processor_Top_tb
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



`timescale 1ns/1ps

module RISC_Processor_Top_tb;

    reg Clk;
    reg Reset;
    wire [7:0]  debug_PC_out;
    wire [31:0] debug_ALU_Result;
    wire        Halt;

    RISC_Processor_Top dut (
        .Clk(Clk),
        .Reset(Reset),
        .debug_PC_out(debug_PC_out),
        .debug_ALU_Result(debug_ALU_Result),
        .Halt(Halt)
    );

    // 10 ns clock
    initial begin
        Clk = 0;
        forever #5 Clk = ~Clk;
    end

    initial begin
        Reset = 1;
        #20 Reset = 0;

        // safety timeout
        #2000;
        $display("TIMEOUT: HALT not reached");
        $finish;
    end

    always @(posedge Clk) begin
        $display("Time=%0t  PC=%h  ALU_Result=%h  Halt=%b",
                 $time, debug_PC_out, debug_ALU_Result, Halt);

        if (Halt) begin
            $display("HALT reached at PC=%h", debug_PC_out);
            $finish;
        end
    end

    initial begin
        $dumpfile("risc.vcd");
        $dumpvars(0, RISC_Processor_Top_tb);
    end

endmodule


