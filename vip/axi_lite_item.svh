`ifndef AXI_LITE_ITEM_SVH
`define AXI_LITE_ITEM_SVH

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

        // Choose the direction first. Without this, 15 of the 16 legal
        // {is_write, strb} pairs are writes, so reads would be rare.
        solve is_write before strb;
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

`endif
