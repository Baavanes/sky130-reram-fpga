// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps

module openframe_reram_controls_tb;
    logic [62:0] gpio_in = '0;
    wire [62:0] gpio_out, gpio_oeb, gpio_inp_dis, gpio_dm0, gpio_dm1, gpio_dm2;
    wire [62:0] analog_io;
    logic [11:0] bias_values = 12'ha59;
    logic configured = 0;
    logic [35:0] fabric_out = '0, fabric_oe = '0;
    logic shared_clk = 0, shared_rst = 1;
    wire [3:0] scan_in [0:1];
    wire [1:0] levelsh_enable;
    wire [11:0] biases [0:1];

    double_wide_openframe_project_wrapper dut (
        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oeb(gpio_oeb),
        .gpio_inp_dis(gpio_inp_dis),
        .gpio_dm0(gpio_dm0),
        .gpio_dm1(gpio_dm1),
        .gpio_dm2(gpio_dm2),
        .analog_io(analog_io)
    );

    assign analog_io[56:45] = bias_values;

    // Probe the pins at each macro, after the wrapper and chip_core wiring.
    `define RERAM0 dut.chip_core.fabric_wrapper.reram_0
    `define RERAM1 dut.chip_core.fabric_wrapper.reram_1
    assign scan_in[0] = {`RERAM0.TM, `RERAM0.ScanInDR, `RERAM0.ScanInDL, `RERAM0.ScanInCC};
    assign scan_in[1] = {`RERAM1.TM, `RERAM1.ScanInDR, `RERAM1.ScanInDL, `RERAM1.ScanInCC};
    assign levelsh_enable = {`RERAM1.i_Levelsh_enable, `RERAM0.i_Levelsh_enable};

    `define RERAM_BIASES(m) \
        {m.Vbias_res, m.VCC_SNEAK, m.dc_bias, m.Vcc_set, m.Vcc_wl_reset, m.Vbias, \
         m.Vcc_wl_set, m.Vcc_wl_read, m.Bias_comp2, m.Vcomp, m.Vcc_read, m.Iref}
    assign biases[0] = `RERAM_BIASES(`RERAM0);
    assign biases[1] = `RERAM_BIASES(`RERAM1);

    initial begin
        // The standalone test drives the FPGA boundary directly.
        force dut.fpga_config_configured_o = configured;
        force dut.fabric_io_out_o = fabric_out;
        force dut.fabric_io_oe_o = fabric_oe;
        force dut.chip_core.fabric_wrapper.RERAM0_CLK = shared_clk;
        force dut.chip_core.fabric_wrapper.RERAM0_RST = shared_rst;

        #1;
        if ({`RERAM1.interface_sel, `RERAM0.interface_sel} !== 2'b00)
            $fatal(1, "Direct interface must be selected on both macros");
        if (biases[0] !== bias_values || biases[1] !== bias_values)
            $fatal(1, "Analog pads must reach both macros");
        if ({`RERAM1.wb_clk_i, `RERAM0.wb_clk_i,
             `RERAM1.wb_rst_i, `RERAM0.wb_rst_i} !== 4'b0011)
            $fatal(1, "Both macros must share the same clock and reset");
        shared_clk = 1;
        shared_rst = 0;
        #1;
        if ({`RERAM1.wb_clk_i, `RERAM0.wb_clk_i,
             `RERAM1.wb_rst_i, `RERAM0.wb_rst_i} !== 4'b1100)
            $fatal(1, "Clock and reset transitions must reach both macros");

        // Walk all independent scan and test GPIOs. ScanOutCC is modeled as
        // a pass-through from ScanInCC, so this also checks output identity.
        for (int bit_index = 0; bit_index < 8; bit_index++) begin
            logic [7:0] pattern;
            pattern = 8'h01 << bit_index;
            {gpio_in[58], gpio_in[44:42], gpio_in[41], gpio_in[39:37]} = pattern;
            #1;
            if ({scan_in[1], scan_in[0]} !== pattern)
                $fatal(1, "Scan or TM input was routed to the wrong macro");
            if ({gpio_out[57], gpio_out[40]} !== {pattern[4], pattern[0]})
                $fatal(1, "ScanOutCC must return on the dedicated output pad");
        end
        gpio_in = '0;

        for (int pin = 37; pin <= 62; pin++) begin
            logic is_analog, is_scan_out;
            is_analog = (pin >= 45 && pin <= 56);
            is_scan_out = (pin == 40 || pin == 57);
            if (gpio_oeb[pin] !== !is_scan_out ||
                gpio_inp_dis[pin] !== (is_analog || is_scan_out) ||
                {gpio_dm2[pin], gpio_dm1[pin], gpio_dm0[pin]} !==
                    (is_analog ? 3'b000 : is_scan_out ? 3'b110 : 3'b001))
                $fatal(1, "GPIO %0d has the wrong pad mode", pin);
        end

        gpio_in[60] = 1;
        gpio_in[62] = 1;
        fabric_oe[35:34] = 2'b11;
        fabric_out[35:34] = 2'b11;
        #1;
        if (levelsh_enable !== 2'b00)
            $fatal(1, "Unconfigured FPGA outputs must leave the level shifters enabled");
        configured = 1;
        fabric_oe[35:34] = 2'b10;
        #1;
        if (levelsh_enable !== 2'b10)
            $fatal(1, "Each FPGA output enable must act independently");

        fabric_oe[35:34] = 2'b11;
        for (int pattern = 0; pattern < 64; pattern++) begin
            logic [1:0] expected;
            {gpio_in[62:59], fabric_out[35:34]} = pattern[5:0];
            expected[0] = gpio_in[60] ? fabric_out[34] : gpio_in[59];
            expected[1] = gpio_in[62] ? fabric_out[35] : gpio_in[61];
            #1;
            if (levelsh_enable !== expected)
                $fatal(1, "Wrong level-shifter mux result for pattern %0d", pattern);
        end

        $display("PASS: independent ReRAM scan, TM, and level-shifter muxes");
        $finish;
    end

    `undef RERAM_BIASES
    `undef RERAM1
    `undef RERAM0
endmodule
