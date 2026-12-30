`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    import axi_lite_test_pkg::*;

    axi4_lite_if axi_if();

    axi4_lite_slave dut (
        .aclk    (axi_if.aclk),
        .aresetn (axi_if.aresetn),
        .awaddr  (axi_if.awaddr),
        .awvalid (axi_if.awvalid),
        .awready (axi_if.awready),
        .wdata   (axi_if.wdata),
        .wstrb   (axi_if.wstrb),
        .wvalid  (axi_if.wvalid),
        .wready  (axi_if.wready),
        .bresp   (axi_if.bresp),
        .bvalid  (axi_if.bvalid),
        .bready  (axi_if.bready),
        .araddr  (axi_if.araddr),
        .arvalid (axi_if.arvalid),
        .arready (axi_if.arready),
        .rdata   (axi_if.rdata),
        .rresp   (axi_if.rresp),
        .rvalid  (axi_if.rvalid),
        .rready  (axi_if.rready)
    );

    axi4_lite_sva protocol_sva (
        .aclk    (axi_if.aclk),
        .aresetn (axi_if.aresetn),
        .awaddr  (axi_if.awaddr),
        .awvalid (axi_if.awvalid),
        .awready (axi_if.awready),
        .wdata   (axi_if.wdata),
        .wstrb   (axi_if.wstrb),
        .wvalid  (axi_if.wvalid),
        .wready  (axi_if.wready),
        .bresp   (axi_if.bresp),
        .bvalid  (axi_if.bvalid),
        .bready  (axi_if.bready),
        .araddr  (axi_if.araddr),
        .arvalid (axi_if.arvalid),
        .arready (axi_if.arready),
        .rdata   (axi_if.rdata),
        .rresp   (axi_if.rresp),
        .rvalid  (axi_if.rvalid),
        .rready  (axi_if.rready)
    );

    initial begin
        axi_if.aclk = 1'b0;
        forever #5 axi_if.aclk = ~axi_if.aclk;
    end

    initial begin
        axi_if.aresetn = 1'b0;

        repeat (5)
            @(posedge axi_if.aclk);

        @(negedge axi_if.aclk);
        axi_if.aresetn = 1'b1;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top);
    end

    initial begin
        uvm_config_db #(virtual axi4_lite_if)::set(
            null,
            "*",
            "vif",
            axi_if
        );

        run_test("axi_lite_full_test");
    end

endmodule
