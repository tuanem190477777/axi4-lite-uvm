`timescale 1ns/1ps

`include "uvm_macros.svh"
import uvm_pkg::*;

interface axi4_lite_if;
    logic        aclk;
    logic        aresetn;

    logic [7:0]  awaddr;
    logic        awvalid;
    logic        awready;

    logic [31:0] wdata;
    logic [3:0]  wstrb;
    logic        wvalid;
    logic        wready;

    logic [1:0]  bresp;
    logic        bvalid;
    logic        bready;

    logic [7:0]  araddr;
    logic        arvalid;
    logic        arready;

    logic [31:0] rdata;
    logic [1:0]  rresp;
    logic        rvalid;
    logic        rready;

    address_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (awvalid && !awready) |=>
            (awvalid && $stable(awaddr))
        )
        else $error("AW CHANNEL CHANGED WHILE WAITING");

    write_data_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (wvalid && !wready) |=>
            (wvalid && $stable({wdata, wstrb}))
        )
        else $error("W CHANNEL CHANGED WHILE WAITING");

    write_response_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (bvalid && !bready) |=>
            (bvalid && $stable(bresp))
        )
        else $error("B CHANNEL CHANGED WHILE WAITING");

    read_address_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (arvalid && !arready) |=>
            (arvalid && $stable(araddr))
        )
        else $error("AR CHANNEL CHANGED WHILE WAITING");

    read_data_stable_while_waiting:
        assert property (
            @(posedge aclk)
            disable iff (!aresetn)
            (rvalid && !rready) |=>
            (rvalid && $stable({rdata, rresp}))
        )
        else $error("R CHANNEL CHANGED WHILE WAITING");

endinterface

class axi_lite_item extends uvm_sequence_item;

    rand bit        is_write;
    rand bit [7:0]  addr;
    rand bit [31:0] data;
    rand bit [3:0]  strb;
    rand int unsigned aw_delay;
    rand int unsigned w_delay;
    rand int unsigned response_delay;

    bit [31:0] read_data;
    bit [1:0]  response;

    constraint delay_constraint {
        aw_delay       inside {[0:3]};
        w_delay        inside {[0:3]};
        response_delay inside {[0:3]};
    }

    constraint strobe_constraint {
        if (is_write)
            strb != 4'b0000;
        else
            strb == 4'b0000;
    }

    `uvm_object_utils_begin(axi_lite_item)
        `uvm_field_int(is_write,      UVM_DEFAULT)
        `uvm_field_int(addr,          UVM_HEX)
        `uvm_field_int(data,          UVM_HEX)
        `uvm_field_int(strb,          UVM_BIN)
        `uvm_field_int(aw_delay,      UVM_DEFAULT)
        `uvm_field_int(w_delay,       UVM_DEFAULT)
        `uvm_field_int(response_delay,UVM_DEFAULT)
        `uvm_field_int(read_data,     UVM_HEX)
        `uvm_field_int(response,      UVM_BIN)
    `uvm_object_utils_end

    function new(string name = "axi_lite_item");
        super.new(name);
    endfunction

endclass

class axi_lite_sequence extends uvm_sequence #(axi_lite_item);

    `uvm_object_utils(axi_lite_sequence)

    function new(string name = "axi_lite_sequence");
        super.new(name);
    endfunction

    task send_transfer(
        input bit        write_kind,
        input bit [7:0]  transfer_addr,
        input bit [31:0] transfer_data,
        input bit [3:0]  transfer_strb
    );
        axi_lite_item item;

        item = axi_lite_item::type_id::create("directed_item");
        start_item(item);

        if (!item.randomize())
            `uvm_fatal("RANDOMIZE", "Directed item randomization failed")

        item.is_write = write_kind;
        item.addr     = transfer_addr;
        item.data     = transfer_data;
        item.strb     = transfer_strb;

        finish_item(item);
    endtask

    virtual task body();
        axi_lite_item item;
        int i;

        send_transfer(1'b0, 8'h00, 32'h00000000, 4'b0000);
        send_transfer(1'b0, 8'h04, 32'h00000000, 4'b0000);
        send_transfer(1'b0, 8'h08, 32'h00000000, 4'b0000);
        send_transfer(1'b0, 8'h0C, 32'h00000000, 4'b0000);

        send_transfer(1'b1, 8'h00, 32'h00000000, 4'b1111);
        send_transfer(1'b1, 8'h04, 32'hFFFFFFFF, 4'b1111);
        send_transfer(1'b1, 8'h08, 32'h12345678, 4'b1111);
        send_transfer(1'b1, 8'h0C, 32'hA5A55A5A, 4'b1111);

        send_transfer(1'b0, 8'h00, 32'h00000000, 4'b0000);
        send_transfer(1'b0, 8'h04, 32'h00000000, 4'b0000);
        send_transfer(1'b0, 8'h08, 32'h00000000, 4'b0000);
        send_transfer(1'b0, 8'h0C, 32'h00000000, 4'b0000);

        send_transfer(1'b1, 8'h0C, 32'hAABBCCDD, 4'b1111);
        send_transfer(1'b1, 8'h0C, 32'h11223344, 4'b0101);
        send_transfer(1'b0, 8'h0C, 32'h00000000, 4'b0000);

        send_transfer(1'b1, 8'h10, 32'hBAD0ADD0, 4'b1111);
        send_transfer(1'b0, 8'h02, 32'h00000000, 4'b0000);

        for (i = 0; i < 50; i++) begin
            item = axi_lite_item::type_id::create(
                $sformatf("random_item_%0d", i)
            );

            start_item(item);

            if (!item.randomize() with {
                addr inside {8'h00, 8'h04, 8'h08, 8'h0C};
            })
                `uvm_fatal("RANDOMIZE", "Random item generation failed")

            finish_item(item);
        end
    endtask

endclass

class axi_lite_sequencer extends uvm_sequencer #(axi_lite_item);

    `uvm_component_utils(axi_lite_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass

class axi_lite_driver extends uvm_driver #(axi_lite_item);

    `uvm_component_utils(axi_lite_driver)

    virtual axi4_lite_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual axi4_lite_if)::get(
            this,
            "",
            "vif",
            vif
        ))
            `uvm_fatal("NOVIF", "AXI4-Lite virtual interface was not found")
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

            seq_item_port.item_done();
        end
    endtask

endclass

class axi_lite_monitor extends uvm_component;

    `uvm_component_utils(axi_lite_monitor)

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

        if (!uvm_config_db #(virtual axi4_lite_if)::get(
            this,
            "",
            "vif",
            vif
        ))
            `uvm_fatal("NOVIF", "AXI4-Lite virtual interface was not found")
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

class axi_lite_agent extends uvm_agent;

    `uvm_component_utils(axi_lite_agent)

    axi_lite_sequencer sequencer;
    axi_lite_driver    driver;
    axi_lite_monitor   monitor;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = axi_lite_sequencer::type_id::create("sequencer", this);
        driver    = axi_lite_driver::type_id::create("driver", this);
        monitor   = axi_lite_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass

class axi_lite_scoreboard extends uvm_component;

    `uvm_component_utils(axi_lite_scoreboard)

    uvm_analysis_imp #(axi_lite_item, axi_lite_scoreboard) analysis_export;

    bit [31:0] reference_registers [0:3];
    int total_count;
    int successful_count;
    int expected_error_count;
    int error_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        foreach (reference_registers[i])
            reference_registers[i] = 32'h00000000;

        total_count          = 0;
        successful_count     = 0;
        expected_error_count = 0;
        error_count          = 0;
    endfunction

    function bit valid_address(bit [7:0] address);
        return
            (address[7:4] == 4'h0) &&
            (address[1:0] == 2'b00);
    endfunction

    function void write(axi_lite_item item);
        bit [1:0] expected_response;
        bit [31:0] expected_data;
        int i;

        total_count++;
        expected_response = valid_address(item.addr) ? 2'b00 : 2'b10;

        if (item.response !== expected_response) begin
            error_count++;
            `uvm_error(
                "SCOREBOARD",
                $sformatf(
                    "Response mismatch addr=0x%02h expected=%0b actual=%0b",
                    item.addr,
                    expected_response,
                    item.response
                )
            )
            return;
        end

        if (!valid_address(item.addr)) begin
            expected_error_count++;

            if (!item.is_write && item.read_data !== 32'h00000000) begin
                error_count++;
                `uvm_error("SCOREBOARD", "Invalid read did not return zero")
            end

            return;
        end

        successful_count++;

        if (item.is_write) begin
            for (i = 0; i < 4; i++) begin
                if (item.strb[i])
                    reference_registers[item.addr[3:2]][i*8 +: 8]
                        = item.data[i*8 +: 8];
            end

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "WRITE PASS addr=0x%02h data=0x%08h strb=%04b",
                    item.addr,
                    item.data,
                    item.strb
                ),
                UVM_LOW
            )
        end else begin
            expected_data = reference_registers[item.addr[3:2]];

            if (item.read_data !== expected_data) begin
                error_count++;
                `uvm_error(
                    "SCOREBOARD",
                    $sformatf(
                        "READ MISMATCH addr=0x%02h expected=0x%08h actual=0x%08h",
                        item.addr,
                        expected_data,
                        item.read_data
                    )
                )
            end else begin
                `uvm_info(
                    "SCOREBOARD",
                    $sformatf(
                        "READ PASS addr=0x%02h data=0x%08h",
                        item.addr,
                        item.read_data
                    ),
                    UVM_LOW
                )
            end
        end
    endfunction

    function void check_phase(uvm_phase phase);
        super.check_phase(phase);

        if (total_count != 67) begin
            error_count++;
            `uvm_error(
                "SCOREBOARD",
                $sformatf("Expected 67 transactions but received %0d", total_count)
            )
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info(
            "SCOREBOARD_REPORT",
            $sformatf(
                "Transactions=%0d Successful=%0d Expected_errors=%0d Errors=%0d",
                total_count,
                successful_count,
                expected_error_count,
                error_count
            ),
            UVM_NONE
        )
    endfunction

endclass

class axi_lite_coverage extends uvm_subscriber #(axi_lite_item);

    `uvm_component_utils(axi_lite_coverage)

    covergroup transfer_coverage with function sample(
        bit       is_write,
        bit [7:0] addr,
        bit [1:0] response,
        bit [3:0] strb
    );
        option.per_instance = 1;

        operation_cp:
            coverpoint is_write {
                bins read_operation  = {1'b0};
                bins write_operation = {1'b1};
            }

        address_cp:
            coverpoint addr {
                bins register_0 = {8'h00};
                bins register_1 = {8'h04};
                bins register_2 = {8'h08};
                bins register_3 = {8'h0C};
                bins invalid_address = default;
            }

        response_cp:
            coverpoint response {
                bins okay_response   = {2'b00};
                bins slverr_response = {2'b10};
            }

        strobe_cp:
            coverpoint strb iff (is_write && response == 2'b00) {
                bins full_write    = {4'b1111};
                bins partial_write = default;
            }

        operation_address_cross:
            cross operation_cp, address_cp;

        operation_response_cross:
            cross operation_cp, response_cp;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        transfer_coverage = new();
    endfunction

    function void write(axi_lite_item item);
        transfer_coverage.sample(
            item.is_write,
            item.addr,
            item.response,
            item.strb
        );
    endfunction

endclass

class axi_lite_env extends uvm_env;

    `uvm_component_utils(axi_lite_env)

    axi_lite_agent      agent;
    axi_lite_scoreboard scoreboard;
    axi_lite_coverage   coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = axi_lite_agent::type_id::create("agent", this);
        scoreboard = axi_lite_scoreboard::type_id::create("scoreboard", this);
        coverage   = axi_lite_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.analysis_port.connect(scoreboard.analysis_export);
        agent.monitor.analysis_port.connect(coverage.analysis_export);
    endfunction

endclass

class axi_lite_test extends uvm_test;

    `uvm_component_utils(axi_lite_test)

    axi_lite_env env;
    virtual axi4_lite_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = axi_lite_env::type_id::create("env", this);

        if (!uvm_config_db #(virtual axi4_lite_if)::get(
            this,
            "",
            "vif",
            vif
        ))
            `uvm_fatal("NOVIF", "AXI4-Lite virtual interface was not found")
    endfunction

    virtual task run_phase(uvm_phase phase);
        axi_lite_sequence seq;

        phase.raise_objection(this);

        seq = axi_lite_sequence::type_id::create("seq");
        seq.start(env.agent.sequencer);

        repeat (5)
            @(posedge vif.aclk);

        phase.drop_objection(this);
    endtask

    function void report_phase(uvm_phase phase);
        real coverage_value;

        super.report_phase(phase);
        coverage_value = env.coverage.transfer_coverage.get_inst_coverage();

        `uvm_info(
            "COVERAGE_REPORT",
            $sformatf("Functional coverage: %0.2f%%", coverage_value),
            UVM_NONE
        )

        if (
            env.scoreboard.error_count == 0 &&
            env.scoreboard.total_count == 67
        ) begin
            `uvm_info("FINAL_RESULT", "TEST PASSED", UVM_NONE)
        end else begin
            `uvm_error("FINAL_RESULT", "TEST FAILED")
        end
    endfunction

endclass

module tb_top;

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

        run_test("axi_lite_test");
    end

endmodule
