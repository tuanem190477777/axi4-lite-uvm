`ifndef AXI_LITE_COVERAGE_SVH
`define AXI_LITE_COVERAGE_SVH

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
                bins misaligned = {
                    [8'h01:8'h03], [8'h05:8'h07], [8'h09:8'h0B], [8'h0D:8'h0F]
                };
                bins out_of_range = {[8'h10:8'hFF]};
            }

        response_cp:
            coverpoint response {
                bins okay_response   = {2'b00};
                bins slverr_response = {2'b10};
            }

        strobe_cp:
            coverpoint strb iff (is_write && response == 2'b00) {
                bins full_write    = {4'b1111};
                bins partial_write = {[4'b0001:4'b1110]};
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

    function void write(axi_lite_item t);
        transfer_coverage.sample(
            t.is_write,
            t.addr,
            t.response,
            t.strb
        );
    endfunction

endclass

`endif
