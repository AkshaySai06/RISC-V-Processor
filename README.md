# Custom 32-Bit Single-Cycle RISC Processor

An elegant, modular **32-Bit Single-Cycle RISC Processor** design written in Verilog and configured for Xilinx Vivado. It features a custom instruction set architecture supporting 32 ALU operations, custom instruction decoding, register file operations, program memory loading, and datapath simulation.

---

## 🚀 Key Features

* **32-Bit Single-Cycle Datapath**: All instructions complete in a single clock cycle, including instruction fetch, decode, register read, ALU execution, data memory access, and register writeback.
* **Custom 32-Op ALU**: Supports classic arithmetic/logical operations, shifts, comparisons, rotations, and custom logical/bit operations.
* **Memory Initialization**: Loads program instructions dynamically from `code.txt` (Instruction Memory) and data values from `mem/data.txt` (Data Memory) using `$readmemh`.
* **Graceful Halt Mechanism**: Includes a specialized `HALT` instruction (`0xFFFFFFFF`) that disables the program counter update and stops the processor.
* **Debug Output Support**: Exposes real-time program counter (`debug_PC_out`) and ALU results (`debug_ALU_Result`) for visual verification in simulations.

---

## 📑 Custom Instruction Format

The processor utilizes a custom, uniform instruction format optimized for arithmetic/logical register-to-register (R-type) operations:

| Bit Range | Field Name | Description |
|---|---|---|
| **[31:27]** | `op` (5 bits) | ALU Operation Code (selects 1 of 32 operations) |
| **[26:22]** | `rs1` (5 bits) | Source Register 1 |
| **[21:17]** | `rs2` (5 bits) | Source Register 2 |
| **[16:12]** | `rd` (5 bits) | Destination Register |
| **[11:0]** | `unused` | Unused bits (reserved for future immediate extensions) |

> 💡 **Special Case:** If the entire instruction is `0xFFFFFFFF`, the Control Unit asserts the `Halt` signal and stops execution.

---

## 🛠️ Supported ALU Operations

The 5-bit opcode (`op` field) maps directly to one of the following 32 distinct operations performed by the ALU:

| Opcode (`op`) | Operation | Description |
|---|---|---|
| `5'd0` | `ADD` | `result = rs1 + rs2` |
| `5'd1` | `SUB` | `result = rs1 - rs2` |
| `5'd2` | `AND` | `result = rs1 & rs2` |
| `5'd3` | `OR` | `result = rs1 \| rs2` |
| `5'd4` | `XOR` | `result = rs1 ^ rs2` |
| `5'd5` | `NOR` | `result = ~(rs1 \| rs2)` |
| `5'd6` | `NAND` | `result = ~(rs1 & rs2)` |
| `5'd7` | `XNOR` | `result = ~(rs1 ^ rs2)` |
| `5'd8` | `INC A` | `result = rs1 + 1` |
| `5'd9` | `DEC A` | `result = rs1 - 1` |
| `5'd10` | `PASS A` | `result = rs1` |
| `5'd11` | `PASS B` | `result = rs2` |
| `5'd12` | `NEG A` | Two's complement of register `rs1` |
| `5'd13` | `SLL1` | Logical shift left by 1 bit |
| `5'd14` | `SRL1` | Logical shift right by 1 bit |
| `5'd15` | `SRA1` | Arithmetic shift right by 1 bit |
| `5'd16` | `SLT` | Set Less Than (signed comparison) |
| `5'd17` | `SLTU` | Set Less Than Unsigned |
| `5'd18` | `EQ` | Set `1` if equal, else `0` |
| `5'd19` | `NEQ` | Set `1` if not equal, else `0` |
| `5'd20` | `GT` | Greater than (signed comparison) |
| `5'd21` | `GE` | Greater than or equal (signed comparison) |
| `5'd22` | `MIN` | Minimum value between signed `rs1` and `rs2` |
| `5'd23` | `MAX` | Maximum value between signed `rs1` and `rs2` |
| `5'd24` | `ABS` | Absolute value of signed `rs1` |
| `5'd25` | `ROTL1` | Rotate left by 1 bit |
| `5'd26` | `ROTR1` | Rotate right by 1 bit |
| `5'd27` | `MUL2` | Fast multiply by 2 (shift left by 1) |
| `5'd28` | `MUL3` | Multiply by 3 (`rs1 * 3`) |
| `5'd29` | `BSET0` | Set Bit 0 of `rs1` |
| `5'd30` | `BCLR0` | Clear Bit 0 of `rs1` |
| `5'd31` | `ZERO` | Force output to zero (`32'b0`) |

---

## 📂 Project Structure

```bash
risc_processor_proj/
├── risc_processor_proj.xpr                     # Xilinx Vivado Project File
├── code.txt                                    # Instruction memory contents (Hex)
├── mem/
│   └── data.txt                                # Data memory contents (Hex)
├── risc_processor_proj.srcs/
│   ├── sources_1/new/
│   │   └── risc_processor.v                    # Top-level & all submodules (PC, ALU, RAM, RegFile, Control Unit)
│   └── sim_1/new/
│       └── RISC_Processor_Top_tb.v             # Testbench module for simulation
├── .gitignore                                  # Git ignore rules for Vivado cache/logs
└── README.md                                   # Project documentation
```

---

## 💻 Simulation & Testing

You can simulate this design using **Xilinx Vivado Simulator (XSim)** or any Verilog simulator (e.g., Icarus Verilog + GTKWave).

### Run with Xilinx Vivado:
1. Open Xilinx Vivado.
2. Select **Open Project** and open the `risc_processor_proj.xpr` file.
3. Locate the testbench file `RISC_Processor_Top_tb.v` in the **Sources** hierarchy under *Simulation Sources*.
4. Right-click the testbench file and select **Run Simulation** -> **Run Behavioral Simulation**.
5. Inspect the output console and the waveform viewer. The testbench prints PC, ALU results, and Halt status step-by-step and automatically outputs a dump file `risc.vcd`.
