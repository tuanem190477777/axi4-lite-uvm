`timescale 1ns/1ps

package axi_lite_test_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import axi_lite_vip_pkg::*;
    import axi_lite_env_pkg::*;

    `include "axi_lite_base_test.svh"
    `include "axi_lite_register_test.svh"
    `include "axi_lite_strobe_test.svh"
    `include "axi_lite_error_test.svh"
    `include "axi_lite_random_test.svh"
    `include "axi_lite_full_test.svh"

endpackage
