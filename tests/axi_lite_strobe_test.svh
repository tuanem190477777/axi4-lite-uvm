`ifndef AXI_LITE_STROBE_TEST_SVH
`define AXI_LITE_STROBE_TEST_SVH

// All WSTRB patterns.
class axi_lite_strobe_test extends axi_lite_base_test;

    `uvm_component_utils(axi_lite_strobe_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_sequences();
        axi_lite_strobe_sequence strobe_seq;

        strobe_seq = axi_lite_strobe_sequence::type_id::create("strobe_seq");
        strobe_seq.start(env.agent.sequencer);
    endtask

endclass

`endif
