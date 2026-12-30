`ifndef AXI_LITE_SEQ_LIB_SVH
`define AXI_LITE_SEQ_LIB_SVH

// Common read and write tasks; every other sequence extends this one.
class axi_lite_base_sequence extends uvm_sequence #(axi_lite_item);

    `uvm_object_utils(axi_lite_base_sequence)

    function new(string name = "axi_lite_base_sequence");
        super.new(name);
    endfunction

    task write_reg(
        input bit [7:0]  transfer_addr,
        input bit [31:0] transfer_data,
        input bit [3:0]  transfer_strb = 4'b1111
    );
        axi_lite_item item;

        item = axi_lite_item::type_id::create("write_item");
        start_item(item);

        if (!item.randomize() with {
            is_write == 1'b1;
            addr     == local::transfer_addr;
            data     == local::transfer_data;
            strb     == local::transfer_strb;
        })
            `uvm_fatal("RANDOMIZE", "Write item randomization failed")

        finish_item(item);
    endtask

    task read_reg(input bit [7:0] transfer_addr);
        axi_lite_item item;

        item = axi_lite_item::type_id::create("read_item");
        start_item(item);

        if (!item.randomize() with {
            is_write == 1'b0;
            addr     == local::transfer_addr;
        })
            `uvm_fatal("RANDOMIZE", "Read item randomization failed")

        finish_item(item);
    endtask

endclass

// Reset values, then write and read back every register.
class axi_lite_register_sequence extends axi_lite_base_sequence;

    `uvm_object_utils(axi_lite_register_sequence)

    function new(string name = "axi_lite_register_sequence");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < 4; i++)
            read_reg(8'(i * 4));

        write_reg(8'h00, 32'h00000000);
        write_reg(8'h04, 32'hFFFFFFFF);
        write_reg(8'h08, 32'h12345678);
        write_reg(8'h0C, 32'hA5A55A5A);

        for (int i = 0; i < 4; i++)
            read_reg(8'(i * 4));
    endtask

endclass

// Every byte-enable pattern on one register.
class axi_lite_strobe_sequence extends axi_lite_base_sequence;

    `uvm_object_utils(axi_lite_strobe_sequence)

    function new(string name = "axi_lite_strobe_sequence");
        super.new(name);
    endfunction

    virtual task body();
        for (int s = 1; s < 16; s++) begin
            write_reg(8'h0C, 32'hAABBCCDD);
            write_reg(8'h0C, 32'h11223344, 4'(s));
            read_reg(8'h0C);
        end
    endtask

endclass

// Misaligned and unmapped addresses must return SLVERR and change nothing.
class axi_lite_error_sequence extends axi_lite_base_sequence;

    `uvm_object_utils(axi_lite_error_sequence)

    function new(string name = "axi_lite_error_sequence");
        super.new(name);
    endfunction

    virtual task body();
        write_reg(8'h00, 32'hCAFEF00D);
        write_reg(8'h02, 32'hBAD0ADD0);
        write_reg(8'h10, 32'hBAD0ADD0);
        write_reg(8'hFC, 32'hBAD0ADD0);
        read_reg(8'h02);
        read_reg(8'h10);
        read_reg(8'hFC);
        read_reg(8'h00);
    endtask

endclass

// Constrained-random traffic; about one transfer in ten uses a bad address.
class axi_lite_random_sequence extends axi_lite_base_sequence;

    `uvm_object_utils(axi_lite_random_sequence)

    int unsigned num_items = 200;

    function new(string name = "axi_lite_random_sequence");
        super.new(name);
    endfunction

    virtual task body();
        axi_lite_item item;

        void'($value$plusargs("NUM_ITEMS=%0d", num_items));

        for (int unsigned i = 0; i < num_items; i++) begin
            item = axi_lite_item::type_id::create($sformatf("random_item_%0d", i));
            start_item(item);

            if (!item.randomize() with {
                addr dist {
                    8'h00 := 9, 8'h04 := 9, 8'h08 := 9, 8'h0C := 9,
                    [8'h10:8'hFF] :/ 2, [8'h01:8'h03] :/ 2
                };
            })
                `uvm_fatal("RANDOMIZE", "Random item randomization failed")

            finish_item(item);
        end
    endtask

endclass

`endif
