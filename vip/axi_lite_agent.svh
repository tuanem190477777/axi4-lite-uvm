`ifndef AXI_LITE_AGENT_SVH
`define AXI_LITE_AGENT_SVH

class axi_lite_agent extends uvm_agent;

    `uvm_component_utils(axi_lite_agent)

    axi_lite_config    cfg;
    axi_lite_sequencer sequencer;
    axi_lite_driver    driver;
    axi_lite_monitor   monitor;
    axi_lite_coverage  coverage;

    uvm_analysis_port #(axi_lite_item) analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(axi_lite_config)::get(this, "", "cfg", cfg))
            `uvm_fatal("NOCFG", "axi_lite_config was not found")

        is_active = cfg.is_active;
        uvm_config_db #(axi_lite_config)::set(this, "*", "cfg", cfg);

        monitor = axi_lite_monitor::type_id::create("monitor", this);

        if (cfg.has_coverage)
            coverage = axi_lite_coverage::type_id::create("coverage", this);

        if (cfg.is_active == UVM_ACTIVE) begin
            sequencer = axi_lite_sequencer::type_id::create("sequencer", this);
            driver    = axi_lite_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        monitor.analysis_port.connect(analysis_port);

        if (cfg.has_coverage)
            monitor.analysis_port.connect(coverage.analysis_export);

        if (cfg.is_active == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass

`endif
