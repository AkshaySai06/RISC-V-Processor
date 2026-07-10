`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.10.2025 19:08:20
// Design Name: 
// Module Name: risc_processor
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


// =======================================================
//  FIXED RISC PROCESSOR TOP-LEVEL + ALL SUBMODULES
// =======================================================

// =======================================================
//  32-BIT RISC PROCESSOR (Single Cycle) - FINAL CLEAN VERSION
//  Debug ALU = 32 bits
// =======================================================

// =======================================================
//  Simple RISC-V-like Processor Top
//  Executes 32 ALU operations then HALTs (0xFFFFFFFF)
// =======================================================
// =======================================================
//  Simple 32-operation ALU Processor
//  - Custom instruction format:
//      [31:27] = ALU operation code (0..31)
//      [26:22] = rs1
//      [21:17] = rs2
//      [16:12] = rd
//      [11:0]  = unused
//  - 0xFFFFFFFF = HALT
// =======================================================
module RISC_Processor_Top (
    input  wire        Clk,
    input  wire        Reset,
    output wire [7:0]  debug_PC_out,
    output wire [31:0] debug_ALU_Result,
    output wire        Halt
);

    wire [31:0] current_PC, next_PC, instruction;
    wire [31:0] read_data1, read_data2, immediate, alu_operand_B;
    wire [31:0] alu_result, mem_data_out, write_data_regfile;

    wire [4:0] rs1_addr, rs2_addr, rd_addr;
    wire RegWrite, MemRead, MemWrite, ALUSrc, MemtoReg;
    wire [4:0] ALUControl;     // 5 bits -> 32 operations
    wire Halt_internal;

    assign Halt = Halt_internal;
    wire PCWrite = ~Halt_internal;

    // ================= Program Counter =================
    ProgramCounter u_pc (
        .PCNext(next_PC),
        .Reset(Reset),
        .Clk(Clk),
        .PCWrite(PCWrite),
        .PCResult(current_PC)
    );

    // ================= Instruction Memory =================
    InstructionMemory u_im (
        .Address(current_PC),
        .Instruction(instruction)
    );

    // =========== NEW FIELD EXTRACT (custom format) ===========
    assign rs1_addr = instruction[26:22];
    assign rs2_addr = instruction[21:17];
    assign rd_addr  = instruction[16:12];

    // ================= Control Unit =================
    ControlUnit u_ctrl (
        .Instruction(instruction),
        .Zero(alu_result == 32'b0),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .ALUControl(ALUControl),
        .MemtoReg(MemtoReg),
        .PCWrite(),
        .Halt(Halt_internal)
    );

    // ================= Register File =================
    RegisterFile u_rf (
        .Clk(Clk),
        .Reset(Reset),
        .RegWrite(RegWrite),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .write_data(write_data_regfile),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ================= Immediate (unused here) =================
    // kept for future extension, ALUSrc is always 0 for now
    assign immediate = 32'b0;
    assign alu_operand_B = ALUSrc ? immediate : read_data2;

    // ================= ALU (32 operations) =================
    ALU u_alu (
        .operand_A(read_data1),
        .operand_B(alu_operand_B),
        .operation(ALUControl),
        .result(alu_result)
    );

    // ================= Data Memory (not used in this program) =================
    DataMemory u_dm (
        .clk(Clk),
        .address(alu_result),
        .write_data(read_data2),
        .mem_read(MemRead),
        .mem_write(MemWrite),
        .read_data(mem_data_out)
    );

    // ================= Writeback MUX =================
    assign write_data_regfile = MemtoReg ? mem_data_out : alu_result;

    // ================= PC = PC + 4 =================
    Adder u_pc_adder (
        .A(current_PC),
        .B(32'd4),
        .Result(next_PC)
    );

    // ================= Debug =================
    assign debug_PC_out     = current_PC[7:0];
    assign debug_ALU_Result = alu_result;

endmodule



// =======================================================
//     Program Counter
// =======================================================
module ProgramCounter (
    input  wire [31:0] PCNext,
    input  wire        Reset,
    input  wire        Clk,
    input  wire        PCWrite,
    output reg  [31:0] PCResult
);
    initial PCResult = 32'h00000000;

    always @(posedge Clk or posedge Reset) begin
        if (Reset)
            PCResult <= 32'h00000000;
        else if (PCWrite)
            PCResult <= PCNext;
    end
endmodule



// =======================================================
//     Instruction Memory  (loads code.txt)
// =======================================================
module InstructionMemory (
    input  wire [31:0] Address,
    output wire [31:0] Instruction
);
    reg [31:0] memory [0:255];

    initial begin
        $readmemh("code.txt", memory);
    end

    assign Instruction = memory[Address[9:2]];  // word addressed

endmodule



// =======================================================
//     Control Unit (very simple now)
// =======================================================
module ControlUnit (
    input  wire [31:0] Instruction,
    input  wire        Zero,
    output reg         RegWrite,
    output reg         MemRead,
    output reg         MemWrite,
    output reg         ALUSrc,
    output reg  [4:0]  ALUControl,
    output reg         MemtoReg,
    output reg         PCWrite,
    output reg         Halt
);

    wire [4:0] op = Instruction[31:27];

    always @(*) begin
        // default behaviour: always execute an ALU op
        RegWrite   = 1'b1;
        MemRead    = 1'b0;
        MemWrite   = 1'b0;
        ALUSrc     = 1'b0;      // use register B
        MemtoReg   = 1'b0;      // write ALU result
        PCWrite    = 1'b1;
        Halt       = 1'b0;
        ALUControl = op;

        // HALT when instruction is all 1's
        if (Instruction == 32'hFFFFFFFF) begin
            Halt     = 1'b1;
            PCWrite  = 1'b0;
            RegWrite = 1'b0;
        end
    end
endmodule



// =======================================================
//     Register File
// =======================================================
module RegisterFile (
    input  wire        Clk,
    input  wire        Reset,
    input  wire        RegWrite,
    input  wire [4:0]  rs1_addr,
    input  wire [4:0]  rs2_addr,
    input  wire [4:0]  rd_addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

    reg [31:0] registers [0:31];
    integer i;

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;
        end else if (RegWrite && rd_addr != 0) begin
            registers[rd_addr] <= write_data;
        end
    end

    assign read_data1 = (rs1_addr == 0) ? 32'b0 : registers[rs1_addr];
    assign read_data2 = (rs2_addr == 0) ? 32'b0 : registers[rs2_addr];

endmodule



// =======================================================
//     32-operation ALU
// =======================================================
module ALU (
    input  wire [31:0] operand_A,
    input  wire [31:0] operand_B,
    input  wire [4:0]  operation,
    output reg  [31:0] result
);

    wire signed [31:0] A_s = operand_A;
    wire signed [31:0] B_s = operand_B;

    always @(*) begin
        case (operation)
            5'd0 : result = operand_A + operand_B;                        // ADD
            5'd1 : result = operand_A - operand_B;                        // SUB
            5'd2 : result = operand_A & operand_B;                        // AND
            5'd3 : result = operand_A | operand_B;                        // OR
            5'd4 : result = operand_A ^ operand_B;                        // XOR
            5'd5 : result = ~(operand_A | operand_B);                     // NOR
            5'd6 : result = ~(operand_A & operand_B);                     // NAND
            5'd7 : result = ~(operand_A ^ operand_B);                     // XNOR
            5'd8 : result = operand_A + 32'd1;                            // INC A
            5'd9 : result = operand_A - 32'd1;                            // DEC A
            5'd10: result = operand_A;                                    // PASS A
            5'd11: result = operand_B;                                    // PASS B
            5'd12: result = -A_s;                                         // NEG A
            5'd13: result = operand_A << 1;                               // SLL1
            5'd14: result = operand_A >> 1;                               // SRL1
            5'd15: result = A_s >>> 1;                                    // SRA1
            5'd16: result = (A_s <  B_s) ? 32'd1 : 32'd0;                 // SLT signed
            5'd17: result = (operand_A < operand_B) ? 32'd1 : 32'd0;      // SLTU unsigned
            5'd18: result = (operand_A == operand_B) ? 32'd1 : 32'd0;     // EQ
            5'd19: result = (operand_A != operand_B) ? 32'd1 : 32'd0;     // NEQ
            5'd20: result = (A_s >  B_s) ? 32'd1 : 32'd0;                 // GT signed
            5'd21: result = (A_s >= B_s) ? 32'd1 : 32'd0;                 // GE signed
            5'd22: result = (A_s <= B_s) ? operand_A : operand_B;         // MIN signed
            5'd23: result = (A_s >= B_s) ? operand_A : operand_B;         // MAX signed
            5'd24: result = (A_s < 0) ? -A_s : A_s;                       // ABS(A)
            5'd25: result = {operand_A[30:0], operand_A[31]};             // ROTL1
            5'd26: result = {operand_A[0],    operand_A[31:1]};           // ROTR1
            5'd27: result = operand_A << 1;                               // MUL2 (A*2)
            5'd28: result = (operand_A * 32'd3);                          // MUL3 (A*3)
            5'd29: result = operand_A | 32'h00000001;                     // BSET0 (set bit0)
            5'd30: result = operand_A & 32'hFFFFFFFE;                     // BCLR0 (clear bit0)
            5'd31: result = 32'b0;                                        // ZERO
            default: result = 32'b0;
        endcase
    end
endmodule



// =======================================================
//     Data Memory
// =======================================================
module DataMemory (
    input  wire        clk,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    input  wire        mem_read,
    input  wire        mem_write,
    output reg  [31:0] read_data
);

    reg [31:0] memory [0:255];

    initial begin
        $readmemh("data.txt", memory);
    end

    always @(posedge clk) begin
        if (mem_write)
            memory[address[9:2]] <= write_data;
    end

    always @(*) begin
        read_data = mem_read ? memory[address[9:2]] : 32'b0;
    end
endmodule



// =======================================================
//     32-bit Adder
// =======================================================
module Adder (
    input  wire [31:0] A,
    input  wire [31:0] B,
    output wire [31:0] Result
);
    assign Result = A + B;
endmodule


