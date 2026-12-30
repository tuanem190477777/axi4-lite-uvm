`ifndef AXI_LITE_RANDOM_TEST_SVH
`define AXI_LITE_RANDOM_TEST_SVH

// Constrained-random traffic, +NUM_ITEMS=<n> sets the length.
class axi_lite_random_test extends axi_lite_base_test;

    `uvm_component_utils(axi_lite_random_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_sequences();
        axi_lite_random_sequence random_seq;

        random_seq = axi_lite_random_sequence::type_id::create("random_seq");
        random_seq.start(env.agent.sequencer);
    endtask

endclass

`endif
