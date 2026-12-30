# AXI4-Lite UVM VIP and Slave Verification

A reusable UVM 1.2 agent (VIP) for AXI4-Lite, used here to verify a 32-bit slave with four registers.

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

## Architecture

```text
axi_lite_*_test
  axi_lite_env
    axi_lite_agent            (active or passive, set by axi_lite_config)
      sequencer -> driver  ->  axi4_lite_if  ->  DUT
      monitor   <------------  axi4_lite_if
        +-> coverage
    axi_lite_scoreboard <- monitor
```

## Files

```text
rtl/    axi4_lite_slave.sv        design under test
vip/    axi4_lite_if.sv           interface
        axi4_lite_sva.sv          protocol assertions
        axi_lite_vip_pkg.sv       package of the reusable agent
        axi_lite_config.svh       settings: interface, active/passive, coverage
        axi_lite_item.svh         transaction
        axi_lite_sequencer.svh
        axi_lite_driver.svh
        axi_lite_monitor.svh
        axi_lite_coverage.svh
        axi_lite_agent.svh
        axi_lite_seq_lib.svh      register, strobe, error and random sequences
env/    axi_lite_env_pkg.sv       scoreboard and environment
tests/  axi_lite_test_pkg.sv      base test and five tests
tb/     tb_top.sv                 clock, reset, DUT, assertions
sim/    filelist.f, run_xrun.sh, eda_testbench.sv
```

## Tests

| Test | Purpose |
|---|---|
| `axi_lite_register_test` | Reset values, write and read back of every register |
| `axi_lite_strobe_test` | All 15 non-zero `WSTRB` patterns |
| `axi_lite_error_test` | `SLVERR` for misaligned and unmapped addresses, registers unchanged |
| `axi_lite_random_test` | Constrained-random traffic, length set by `+NUM_ITEMS=<n>` (200) |
| `axi_lite_full_test` | All sequences in one run (default) |

Every test checks that the scoreboard received as many transfers as the driver sent.

## Assertions

- Write address remains stable while `AWVALID=1` and `AWREADY=0`
- Write data and strobes remain stable while `WVALID=1` and `WREADY=0`
- Write response remains stable while `BVALID=1` and `BREADY=0`
- Read address remains stable while `ARVALID=1` and `ARREADY=0`
- Read data and response remain stable while `RVALID=1` and `RREADY=0`

## Results

Cadence Xcelium 25.03 with UVM 1.2 on EDA Playground, default seed, 2026-12-30:

| Run | Result |
|---|---|
| `axi_lite_full_test` | PASS: 265 transfers (31 expected `SLVERR`), 0 errors, functional coverage 100% |

Five faults were injected into the slave, one per run, to test the testbench:

| Fault | Caught by |
|---|---|
| Byte lane 3 ignores `WSTRB` | Scoreboard |
| Misaligned address returns `OKAY` | Scoreboard |
| One wrong data bit when reading `0x08` | Scoreboard |
| `BVALID` drops before `BREADY` and is lost | Assertion, then the test timeout |
| `BVALID` drops for one cycle, then returns | Assertion only |

## Reusing the agent

Create an `axi_lite_config`, set `vif` and, for a bus that another master drives, `is_active = UVM_PASSIVE`; store it with `uvm_config_db` under the name `cfg` for the agent.

## Run with Cadence Xcelium

```bash
cd sim
bash run_xrun.sh full 1
```

## Run on EDA Playground

Playground keeps all files in one folder, and the packages include their files by name, so no edit is needed.

1. Select `SystemVerilog/Verilog`, `UVM 1.2` and a simulator that supports UVM, such as Cadence Xcelium.
2. Paste `rtl/axi4_lite_slave.sv` into `design.sv` and `sim/eda_testbench.sv` into `testbench.sv`.
3. With the `+` button of the testbench pane, upload the files of `vip/`, `env/`, `tests/` and `tb/`.
4. Compile options: `-access +rwc -coverage all -top tb_top`. Run options: `+UVM_TESTNAME=axi_lite_full_test`.
5. The run passes when it prints `FINAL_RESULT TEST PASSED` and `UVM_ERROR : 0`.

## Limits

One outstanding transfer at a time; the driver does not issue a read and a write in parallel.
