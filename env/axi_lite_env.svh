`ifndef AXI_LITE_ENV_SVH
`define AXI_LITE_ENV_SVH

class axi_lite_env extends uvm_env;

    `uvm_component_utils(axi_lite_env)

    axi_lite_agent      agent;
    axi_lite_scoreboard scoreboard;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = axi_lite_agent::type_id::create("agent", this);
        scoreboard = axi_lite_scoreboard::type_id::create("scoreboard", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.analysis_port.connect(scoreboard.analysis_export);
    endfunction

endclass

`endif
