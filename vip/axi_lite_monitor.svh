`ifndef AXI_LITE_MONITOR_SVH
`define AXI_LITE_MONITOR_SVH

class axi_lite_monitor extends uvm_monitor;

    `uvm_component_utils(axi_lite_monitor)

    axi_lite_config      cfg;
    virtual axi4_lite_if vif;
    uvm_analysis_port #(axi_lite_item) analysis_port;

    bit        aw_seen;
    bit [7:0]  captured_awaddr;
    bit        w_seen;
    bit [31:0] captured_wdata;
    bit [3:0]  captured_wstrb;
    bit        ar_seen;
    bit [7:0]  captured_araddr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(axi_lite_config)::get(this, "", "cfg", cfg))
            `uvm_fatal("NOCFG", "axi_lite_config was not found")

        vif = cfg.vif;
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_lite_item item;

        aw_seen = 1'b0;
        w_seen  = 1'b0;
        ar_seen = 1'b0;

        forever begin
            @(posedge vif.aclk);

            if (!vif.aresetn) begin
                aw_seen = 1'b0;
                w_seen  = 1'b0;
                ar_seen = 1'b0;
            end else begin
                if (vif.awvalid && vif.awready) begin
                    captured_awaddr = vif.awaddr;
                    aw_seen = 1'b1;
                end

                if (vif.wvalid && vif.wready) begin
                    captured_wdata = vif.wdata;
                    captured_wstrb = vif.wstrb;
                    w_seen = 1'b1;
                end

                if (vif.bvalid && vif.bready) begin
                    if (!aw_seen || !w_seen)
                        `uvm_error("MONITOR", "Write response without AW/W capture")

                    item = axi_lite_item::type_id::create("monitored_write");
                    item.is_write = 1'b1;
                    item.addr     = captured_awaddr;
                    item.data     = captured_wdata;
                    item.strb     = captured_wstrb;
                    item.response = vif.bresp;
                    analysis_port.write(item);

                    aw_seen = 1'b0;
                    w_seen  = 1'b0;
                end

                if (vif.arvalid && vif.arready) begin
                    captured_araddr = vif.araddr;
                    ar_seen = 1'b1;
                end

                if (vif.rvalid && vif.rready) begin
                    if (!ar_seen)
                        `uvm_error("MONITOR", "Read response without AR capture")

                    item = axi_lite_item::type_id::create("monitored_read");
                    item.is_write = 1'b0;
                    item.addr      = captured_araddr;
                    item.data      = 32'h00000000;
                    item.strb      = 4'b0000;
                    item.read_data = vif.rdata;
                    item.response  = vif.rresp;
                    analysis_port.write(item);

                    ar_seen = 1'b0;
                end
            end
        end
    endtask

endclass

`endif
