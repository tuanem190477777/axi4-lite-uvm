# AXI4-Lite Slave UVM Verification

## Overview

This project implements and verifies a 32-bit AXI4-Lite slave with four memory-mapped registers. The RTL supports independent write-address and write-data channels, byte write strobes, read and write responses, backpressure and error responses for invalid addresses.

The verification environment is built with UVM 1.2 and includes constrained-random sequences, a protocol driver, passive monitor, reference-model scoreboard, SystemVerilog Assertions and functional coverage.

## Register Map

| Address | Register | Reset Value |
|---:|---|---:|
| `0x00` | Register 0 | `0x00000000` |
| `0x04` | Register 1 | `0x00000000` |
| `0x08` | Register 2 | `0x00000000` |
| `0x0C` | Register 3 | `0x00000000` |

Valid accesses return `OKAY`. Invalid or misaligned addresses return `SLVERR`.

## AXI4-Lite Channels

| Channel | Signals | Purpose |
|---|---|---|
| Write address | `AWADDR`, `AWVALID`, `AWREADY` | Transfers the write address |
| Write data | `WDATA`, `WSTRB`, `WVALID`, `WREADY` | Transfers write data and byte enables |
| Write response | `BRESP`, `BVALID`, `BREADY` | Reports write completion |
| Read address | `ARADDR`, `ARVALID`, `ARREADY` | Transfers the read address |
| Read data | `RDATA`, `RRESP`, `RVALID`, `RREADY` | Returns read data and response |

Every channel completes a transfer when both `VALID` and `READY` are high on a rising clock edge.

## UVM Architecture

```text
Sequence
   |
Sequencer
   |
Driver ---> AXI4-Lite Interface ---> DUT
                                      |
Monitor ------------------------------+
   |
   +--> Scoreboard
   |
   +--> Functional Coverage
```

## UVM Components

- `axi_lite_item`: sequence item containing operation, address, data, strobe and delays
- `axi_lite_sequence`: directed and constrained-random stimulus
- `axi_lite_sequencer`: sequence-to-driver transaction channel
- `axi_lite_driver`: drives all five AXI4-Lite channels
- `axi_lite_monitor`: reconstructs completed read and write transactions
- `axi_lite_agent`: contains the sequencer, driver and monitor
- `axi_lite_scoreboard`: maintains and checks a four-register reference model
- `axi_lite_coverage`: samples operation, address, response and write-strobe coverage
- `axi_lite_env`: connects the agent, scoreboard and coverage subscriber
- `axi_lite_test`: runs the sequence and reports the final result

## Verification Plan

| Test | Purpose |
|---|---|
| Reset reads | Verify all register reset values |
| Directed writes | Write boundary and representative values |
| Directed reads | Compare all registers against the reference model |
| Partial write | Verify byte updates using `WSTRB` |
| Invalid accesses | Verify `SLVERR` for unmapped and misaligned addresses |
| Independent AW/W delays | Verify independent write-address and write-data channels |
| Backpressure | Delay `BREADY` and `RREADY` while responses remain stable |
| Random traffic | Execute 50 constrained-random valid transfers |

## Assertions

- Write address remains stable while `AWVALID=1` and `AWREADY=0`
- Write data and strobes remain stable while `WVALID=1` and `WREADY=0`
- Write response remains stable while `BVALID=1` and `BREADY=0`
- Read address remains stable while `ARVALID=1` and `ARREADY=0`
- Read data and response remain stable while `RVALID=1` and `RREADY=0`

## Project Structure

```text
axi4_lite_uvm_verification/
├── design.sv
├── testbench.sv
└── README.md
```

## Running on EDA Playground

1. Select `SystemVerilog/Verilog`.
2. Select `UVM 1.2` under UVM/OVM.
3. Select `Cadence Xcelium 25.03`.
4. Paste `design.sv` into the Design pane.
5. Paste `testbench.sv` into the Testbench pane.
6. Use the following compile options:

```text
-access +rwc -coverage all -top tb_top
```

7. Leave Run Options empty.
8. Enable `Open EPWave after run`.
9. Click `Run`.

## Expected Result

```text
Transactions=67 Successful=65 Expected_errors=2 Errors=0
Functional coverage: 100.00%
FINAL_RESULT TEST PASSED
UVM_ERROR : 0
UVM_FATAL : 0
```

## Important Waveform Signals

- `axi_if.aclk`, `axi_if.aresetn`
- `axi_if.awaddr`, `axi_if.awvalid`, `axi_if.awready`
- `axi_if.wdata`, `axi_if.wstrb`, `axi_if.wvalid`, `axi_if.wready`
- `axi_if.bresp`, `axi_if.bvalid`, `axi_if.bready`
- `axi_if.araddr`, `axi_if.arvalid`, `axi_if.arready`
- `axi_if.rdata`, `axi_if.rresp`, `axi_if.rvalid`, `axi_if.rready`
- `dut.registers[0]` through `dut.registers[3]`

## Skills Demonstrated

- AMBA AXI4-Lite protocol fundamentals
- Five-channel ready/valid handshaking
- Independent write-address and write-data handling
- Byte-enable writes with `WSTRB`
- UVM sequence, driver, monitor, agent and environment development
- Reference-model scoreboard
- Protocol assertions
- Constrained-random verification
- Functional and cross coverage
- Cadence Xcelium simulation and EPWave analysis
