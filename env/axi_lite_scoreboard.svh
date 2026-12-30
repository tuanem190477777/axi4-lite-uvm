`ifndef AXI_LITE_SCOREBOARD_SVH
`define AXI_LITE_SCOREBOARD_SVH

class axi_lite_scoreboard extends uvm_scoreboard;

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

        if (total_count == 0) begin
            error_count++;
            `uvm_error("SCOREBOARD", "No transaction reached the scoreboard")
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

`endif
