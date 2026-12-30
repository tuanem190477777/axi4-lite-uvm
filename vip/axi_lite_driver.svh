`ifndef AXI_LITE_DRIVER_SVH
`define AXI_LITE_DRIVER_SVH

class axi_lite_driver extends uvm_driver #(axi_lite_item);

    `uvm_component_utils(axi_lite_driver)

    axi_lite_config      cfg;
    virtual axi4_lite_if vif;

    // Number of transfers driven; the test compares it with the scoreboard.
    int unsigned driven_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(axi_lite_config)::get(this, "", "cfg", cfg))
            `uvm_fatal("NOCFG", "axi_lite_config was not found")

        vif = cfg.vif;
    endfunction

    task initialize_master();
        vif.awaddr  <= 8'h00;
        vif.awvalid <= 1'b0;
        vif.wdata   <= 32'h00000000;
        vif.wstrb   <= 4'b0000;
        vif.wvalid  <= 1'b0;
        vif.bready  <= 1'b0;
        vif.araddr  <= 8'h00;
        vif.arvalid <= 1'b0;
        vif.rready  <= 1'b0;
    endtask

    task drive_aw_channel(axi_lite_item item);
        repeat (item.aw_delay)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.awaddr  <= item.addr;
        vif.awvalid <= 1'b1;

        @(posedge vif.aclk);
        while (vif.awready !== 1'b1)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.awvalid <= 1'b0;
    endtask

    task drive_w_channel(axi_lite_item item);
        repeat (item.w_delay)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.wdata  <= item.data;
        vif.wstrb  <= item.strb;
        vif.wvalid <= 1'b1;

        @(posedge vif.aclk);
        while (vif.wready !== 1'b1)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.wvalid <= 1'b0;
    endtask

    task drive_write(axi_lite_item item);
        fork
            drive_aw_channel(item);
            drive_w_channel(item);
        join

        repeat (item.response_delay)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.bready <= 1'b1;

        @(posedge vif.aclk);
        while (vif.bvalid !== 1'b1)
            @(posedge vif.aclk);

        item.response = vif.bresp;

        @(negedge vif.aclk);
        vif.bready <= 1'b0;
    endtask

    task drive_read(axi_lite_item item);
        repeat (item.aw_delay)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.araddr  <= item.addr;
        vif.arvalid <= 1'b1;

        @(posedge vif.aclk);
        while (vif.arready !== 1'b1)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.arvalid <= 1'b0;

        repeat (item.response_delay)
            @(posedge vif.aclk);

        @(negedge vif.aclk);
        vif.rready <= 1'b1;

        @(posedge vif.aclk);
        while (vif.rvalid !== 1'b1)
            @(posedge vif.aclk);

        item.read_data = vif.rdata;
        item.response  = vif.rresp;

        @(negedge vif.aclk);
        vif.rready <= 1'b0;
    endtask

    virtual task run_phase(uvm_phase phase);
        axi_lite_item item;

        initialize_master();

        while (vif.aresetn !== 1'b1)
            @(posedge vif.aclk);

        forever begin
            seq_item_port.get_next_item(item);

            if (item.is_write)
                drive_write(item);
            else
                drive_read(item);

            driven_count++;
            seq_item_port.item_done();
        end
    endtask

endclass

`endif
