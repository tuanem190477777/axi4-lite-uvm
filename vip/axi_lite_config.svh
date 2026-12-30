`ifndef AXI_LITE_CONFIG_SVH
`define AXI_LITE_CONFIG_SVH

// One object holds every setting of the agent.
class axi_lite_config extends uvm_object;

    `uvm_object_utils(axi_lite_config)

    virtual axi4_lite_if vif;

    // UVM_ACTIVE : sequencer + driver + monitor
    // UVM_PASSIVE: monitor only, for a bus that another master drives
    uvm_active_passive_enum is_active = UVM_ACTIVE;
    bit has_coverage = 1'b1;

    function new(string name = "axi_lite_config");
        super.new(name);
    endfunction

endclass

`endif
