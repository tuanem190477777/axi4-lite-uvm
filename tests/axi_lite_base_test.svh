`ifndef AXI_LITE_BASE_TEST_SVH
`define AXI_LITE_BASE_TEST_SVH

// Builds the environment, runs run_sequences() and reports the result.
class axi_lite_base_test extends uvm_test;

    `uvm_component_utils(axi_lite_base_test)

    axi_lite_env    env;
    axi_lite_config cfg;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // End a hung run with a fatal error; +UVM_TIMEOUT can change it.
        uvm_root::get().set_timeout(1ms, 1);

        cfg = axi_lite_config::type_id::create("cfg");

        if (!uvm_config_db #(virtual axi4_lite_if)::get(this, "", "vif", cfg.vif))
            `uvm_fatal("NOVIF", "AXI4-Lite virtual interface was not found")

        uvm_config_db #(axi_lite_config)::set(this, "env.agent", "cfg", cfg);
        env = axi_lite_env::type_id::create("env", this);
    endfunction

    // Each test overrides this task.
    virtual task run_sequences();
        `uvm_fatal("TEST", "Select a test with +UVM_TESTNAME")
    endtask

    virtual task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_sequences();

        repeat (5)
            @(posedge cfg.vif.aclk);

        phase.drop_objection(this);
    endtask

    function void check_phase(uvm_phase phase);
        super.check_phase(phase);

        if (env.agent.driver.driven_count != env.scoreboard.total_count)
            `uvm_error("TEST", $sformatf(
                "Driver sent %0d transfers, scoreboard checked %0d",
                env.agent.driver.driven_count, env.scoreboard.total_count))
    endfunction

    function void report_phase(uvm_phase phase);
        uvm_report_server server;

        super.report_phase(phase);
        server = uvm_report_server::get_server();

        if (cfg.has_coverage)
            `uvm_info("COVERAGE_REPORT", $sformatf("Functional coverage: %0.2f%%",
                env.agent.coverage.transfer_coverage.get_inst_coverage()), UVM_NONE)

        if (server.get_severity_count(UVM_ERROR) == 0 &&
            server.get_severity_count(UVM_FATAL) == 0)
            `uvm_info("FINAL_RESULT", "TEST PASSED", UVM_NONE)
        else
            `uvm_info("FINAL_RESULT", "TEST FAILED", UVM_NONE)
    endfunction

endclass

`endif
