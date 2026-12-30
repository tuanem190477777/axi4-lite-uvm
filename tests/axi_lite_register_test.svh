`ifndef AXI_LITE_REGISTER_TEST_SVH
`define AXI_LITE_REGISTER_TEST_SVH

// Reset values, register write and read back.
class axi_lite_register_test extends axi_lite_base_test;

    `uvm_component_utils(axi_lite_register_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_sequences();
        axi_lite_register_sequence register_seq;

        register_seq = axi_lite_register_sequence::type_id::create("register_seq");
        register_seq.start(env.agent.sequencer);
    endtask

endclass

`endif
