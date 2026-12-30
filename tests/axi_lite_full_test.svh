`ifndef AXI_LITE_FULL_TEST_SVH
`define AXI_LITE_FULL_TEST_SVH

// All sequences in one run.
class axi_lite_full_test extends axi_lite_base_test;

    `uvm_component_utils(axi_lite_full_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_sequences();
        axi_lite_register_sequence register_seq;
        axi_lite_strobe_sequence strobe_seq;
        axi_lite_error_sequence error_seq;
        axi_lite_random_sequence random_seq;

        register_seq = axi_lite_register_sequence::type_id::create("register_seq");
        register_seq.start(env.agent.sequencer);

        strobe_seq = axi_lite_strobe_sequence::type_id::create("strobe_seq");
        strobe_seq.start(env.agent.sequencer);

        error_seq = axi_lite_error_sequence::type_id::create("error_seq");
        error_seq.start(env.agent.sequencer);

        random_seq = axi_lite_random_sequence::type_id::create("random_seq");
        random_seq.start(env.agent.sequencer);
    endtask

endclass

`endif
