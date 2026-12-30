`timescale 1ns/1ps

// Protocol checks: a channel must hold its payload while VALID waits for READY.
module axi4_lite_sva (
    input logic        aclk,
    input logic        aresetn,
    input logic [7:0]  awaddr,
    input logic        awvalid,
    input logic        awready,
    input logic [31:0] wdata,
    input logic [3:0]  wstrb,
    input logic        wvalid,
    input logic        wready,
    input logic [1:0]  bresp,
    input logic        bvalid,
    input logic        bready,
    input logic [7:0]  araddr,
    input logic        arvalid,
    input logic        arready,
    input logic [31:0] rdata,
    input logic [1:0]  rresp,
    input logic        rvalid,
    input logic        rready
);

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    address_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (awvalid && !awready) |=>
            (awvalid && $stable(awaddr))
        )
        else `uvm_error("SVA", "AW CHANNEL CHANGED WHILE WAITING")

    write_data_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (wvalid && !wready) |=>
            (wvalid && $stable({wdata, wstrb}))
        )
        else `uvm_error("SVA", "W CHANNEL CHANGED WHILE WAITING")

    write_response_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (bvalid && !bready) |=>
            (bvalid && $stable(bresp))
        )
        else `uvm_error("SVA", "B CHANNEL CHANGED WHILE WAITING")

    read_address_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (arvalid && !arready) |=>
            (arvalid && $stable(araddr))
        )
        else `uvm_error("SVA", "AR CHANNEL CHANGED WHILE WAITING")

    read_data_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (rvalid && !rready) |=>
            (rvalid && $stable({rdata, rresp}))
        )
        else `uvm_error("SVA", "R CHANNEL CHANGED WHILE WAITING")

endmodule
