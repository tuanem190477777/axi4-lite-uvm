`timescale 1ns/1ps

module axi4_lite_slave (
    input  logic        aclk,
    input  logic        aresetn,

    input  logic [7:0]  awaddr,
    input  logic        awvalid,
    output logic        awready,

    input  logic [31:0] wdata,
    input  logic [3:0]  wstrb,
    input  logic        wvalid,
    output logic        wready,

    output logic [1:0]  bresp,
    output logic        bvalid,
    input  logic        bready,

    input  logic [7:0]  araddr,
    input  logic        arvalid,
    output logic        arready,

    output logic [31:0] rdata,
    output logic [1:0]  rresp,
    output logic        rvalid,
    input  logic        rready
);

    logic [31:0] registers [0:3];

    logic        aw_pending;
    logic [7:0]  awaddr_hold;
    logic        w_pending;
    logic [31:0] wdata_hold;
    logic [3:0]  wstrb_hold;

    integer i;

    function automatic logic valid_address(input logic [7:0] address);
        valid_address =
            (address[7:4] == 4'h0) &&
            (address[1:0] == 2'b00);
    endfunction

    always_comb begin
        awready = !aw_pending && !bvalid;
        wready  = !w_pending && !bvalid;
        arready = !rvalid;
    end

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            aw_pending <= 1'b0;
            awaddr_hold <= 8'h00;
            w_pending  <= 1'b0;
            wdata_hold <= 32'h00000000;
            wstrb_hold <= 4'b0000;
            bresp      <= 2'b00;
            bvalid     <= 1'b0;

            for (i = 0; i < 4; i++)
                registers[i] <= 32'h00000000;
        end else begin
            if (awvalid && awready) begin
                aw_pending <= 1'b1;
                awaddr_hold <= awaddr;
            end

            if (wvalid && wready) begin
                w_pending <= 1'b1;
                wdata_hold <= wdata;
                wstrb_hold <= wstrb;
            end

            if (aw_pending && w_pending && !bvalid) begin
                if (valid_address(awaddr_hold)) begin
                    for (i = 0; i < 4; i++) begin
                        if (wstrb_hold[i])
                            registers[awaddr_hold[3:2]][i*8 +: 8]
                                <= wdata_hold[i*8 +: 8];
                    end

                    bresp <= 2'b00;
                end else begin
                    bresp <= 2'b10;
                end

                aw_pending <= 1'b0;
                w_pending  <= 1'b0;
                bvalid     <= 1'b1;
            end

            if (bvalid && bready)
                bvalid <= 1'b0;
        end
    end

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            rdata  <= 32'h00000000;
            rresp  <= 2'b00;
            rvalid <= 1'b0;
        end else begin
            if (arvalid && arready) begin
                if (valid_address(araddr)) begin
                    rdata <= registers[araddr[3:2]];
                    rresp <= 2'b00;
                end else begin
                    rdata <= 32'h00000000;
                    rresp <= 2'b10;
                end

                rvalid <= 1'b1;
            end

            if (rvalid && rready)
                rvalid <= 1'b0;
        end
    end

endmodule
