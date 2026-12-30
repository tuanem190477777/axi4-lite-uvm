`ifndef AXI_LITE_ERROR_TEST_SVH
`define AXI_LITE_ERROR_TEST_SVH

// SLVERR for misaligned and unmapped addresses.
class axi_lite_error_test extends axi_lite_base_test;

    `uvm_component_utils(axi_lite_error_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_sequences();
        axi_lite_error_sequence error_seq;

        error_seq = axi_lite_error_sequence::type_id::create("error_seq");
        error_seq.start(env.agent.sequencer);
    endtask

endclass

`endif
