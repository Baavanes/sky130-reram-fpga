// SPDX-FileCopyrightText: © 2025 Leo Moser <leo.moser@pm.me>
// SPDX-License-Identifier: Apache-2.0

`timescale 1 ns / 1 ps
`default_nettype none

reg [1023:0] firmware_file;
module chip_top_tb;

    localparam NUM_GPIO = 63;
    localparam NUM_FPGA_PADS = 28;

    /*initial begin
        `ifdef DUMP_WAVEFORMS
            $dumpfile("chip_top_tb.fst");
            $dumpvars(0, chip_top_tb);
        `endif
    end*/

    `ifdef USE_POWER_PINS
    wire vddio;
    wire vssio;
    wire vccd;
    wire vssd;
    wire vdda;
    wire vssa;
    wire vdda1;
    wire vssa1;
    wire vccd1;
    wire vssd1;
    wire vdda2;
    wire vssa2;
    wire vccd2;
    wire vssd2;
    `endif

    wire [NUM_GPIO-1:0] gpio_in;
    wire [NUM_GPIO-1:0] gpio_in_h;
    wire [NUM_GPIO-1:0] gpio_out;
    wire [NUM_GPIO-1:0] gpio_oeb;
    wire [NUM_GPIO-1:0] gpio_inp_dis;
    wire [NUM_GPIO-1:0] gpio_ib_mode_sel;
    wire [NUM_GPIO-1:0] gpio_vtrip_sel;
    wire [NUM_GPIO-1:0] gpio_slow_sel;
    wire [NUM_GPIO-1:0] gpio_holdover;
    wire [NUM_GPIO-1:0] gpio_analog_en;
    wire [NUM_GPIO-1:0] gpio_analog_sel;
    wire [NUM_GPIO-1:0] gpio_analog_pol;
    wire [NUM_GPIO-1:0] gpio_dm0;
    wire [NUM_GPIO-1:0] gpio_dm1;
    wire [NUM_GPIO-1:0] gpio_dm2;
    wire [NUM_GPIO-1:0] analog_io;
    wire [NUM_GPIO-1:0] analog_noesd_io;
    
    wire fpga_cs_n_PAD;
    wire fpga_sclk_PAD;
    wire fpga_mosi_PAD;
    wire fpga_miso_PAD;
    
    `ifdef BITSTREAM_FLASH
    
    // SPI Flash - Bitstream
    spiflash_powered i_spiflash_powered (
	    .csb (fpga_cs_n_PAD),
	    .clk (fpga_sclk_PAD),
	    .io0 (fpga_mosi_PAD), // MOSI
	    .io1 (fpga_miso_PAD), // MISO
	    .io2 (  ),
	    .io3 (  )
    );
    
    // Pull down z to 0
    //assign (pull1, pull0) io_fpga_miso_PAD = 1'b0;
    
    `else

    assign fpga_cs_n_PAD = 1'b1;
    assign fpga_sclk_PAD = 1'b0;
    assign fpga_mosi_PAD = 1'b0;

    `endif
    
    wire fpga_clk_PAD;
    wire fpga_rst_n_PAD;

    wire fpga_mode_PAD;
    wire fpga_config_busy_PAD;
    wire fpga_config_configured_PAD;

    wire [NUM_FPGA_PADS-1:0] fabric_io_PAD;

    // -------------------------

    assign gpio_in[0] = fpga_clk_PAD;
    assign gpio_in[1] = fpga_rst_n_PAD;

    assign gpio_in[2] = fpga_sclk_PAD;
    assign gpio_in[3] = fpga_cs_n_PAD;
    assign gpio_in[4] = fpga_mosi_PAD;
    assign gpio_in[5] = fpga_miso_PAD;

    assign gpio_in[6] = fpga_mode_PAD;
    
    genvar i;
    generate
      for (i = 0; i < NUM_FPGA_PADS; i = i + 1) begin : gen_io
        assign fabric_io_PAD[i] = ~gpio_oeb[i + 9] ? gpio_out[i + 9] : 1'bz;
      end
    endgenerate
    
    assign gpio_in[9 +: NUM_FPGA_PADS] = fabric_io_PAD;

    // Hold scan and test inputs low.
    assign gpio_in[44:37] = '0;
    assign gpio_in[58:57] = '0;

    // Select GPIO control and enable both macros' level shifters.
    assign gpio_in[59] = 1'b1;
    assign gpio_in[60] = 1'b0;
    assign gpio_in[61] = 1'b1;
    assign gpio_in[62] = 1'b0;
    
    // ---------------------------
    
    assign fpga_sclk_PAD = ~gpio_oeb[2] ? gpio_out[2] : 1'bz;
    assign fpga_cs_n_PAD = ~gpio_oeb[3] ? gpio_out[3] : 1'bz;
    assign fpga_mosi_PAD = ~gpio_oeb[4] ? gpio_out[4] : 1'bz;
    assign fpga_miso_PAD = ~gpio_oeb[5] ? gpio_out[5] : 1'bz;
    
    assign fpga_config_busy_PAD = gpio_out[7];
    assign fpga_config_configured_PAD = gpio_out[8];
    
    // ---------------------------
    
    wire fabric_io_PAD_0, fabric_io_PAD_1, fabric_io_PAD_2, fabric_io_PAD_3;
    wire fabric_io_PAD_4, fabric_io_PAD_5, fabric_io_PAD_6, fabric_io_PAD_7;
    wire fabric_io_PAD_8, fabric_io_PAD_9, fabric_io_PAD_10, fabric_io_PAD_11;
    wire fabric_io_PAD_12, fabric_io_PAD_13, fabric_io_PAD_14, fabric_io_PAD_15;
    wire fabric_io_PAD_16, fabric_io_PAD_17, fabric_io_PAD_18, fabric_io_PAD_19;
    wire fabric_io_PAD_20, fabric_io_PAD_21, fabric_io_PAD_22, fabric_io_PAD_23;
    wire fabric_io_PAD_24, fabric_io_PAD_25, fabric_io_PAD_26, fabric_io_PAD_27;
    
    // Split the vector into bits, so that
    // cocotb can access them individually.
    // A pad can drive or be driven by cocotb.
    tran (fabric_io_PAD_0, fabric_io_PAD[0]);
    tran (fabric_io_PAD_1, fabric_io_PAD[1]);
    tran (fabric_io_PAD_2, fabric_io_PAD[2]);
    tran (fabric_io_PAD_3, fabric_io_PAD[3]);
    tran (fabric_io_PAD_4, fabric_io_PAD[4]);
    tran (fabric_io_PAD_5, fabric_io_PAD[5]);
    tran (fabric_io_PAD_6, fabric_io_PAD[6]);
    tran (fabric_io_PAD_7, fabric_io_PAD[7]);
    tran (fabric_io_PAD_8, fabric_io_PAD[8]);
    tran (fabric_io_PAD_9, fabric_io_PAD[9]);
    tran (fabric_io_PAD_10, fabric_io_PAD[10]);
    tran (fabric_io_PAD_11, fabric_io_PAD[11]);
    tran (fabric_io_PAD_12, fabric_io_PAD[12]);
    tran (fabric_io_PAD_13, fabric_io_PAD[13]);
    tran (fabric_io_PAD_14, fabric_io_PAD[14]);
    tran (fabric_io_PAD_15, fabric_io_PAD[15]);
    tran (fabric_io_PAD_16, fabric_io_PAD[16]);
    tran (fabric_io_PAD_17, fabric_io_PAD[17]);
    tran (fabric_io_PAD_18, fabric_io_PAD[18]);
    tran (fabric_io_PAD_19, fabric_io_PAD[19]);
    tran (fabric_io_PAD_20, fabric_io_PAD[20]);
    tran (fabric_io_PAD_21, fabric_io_PAD[21]);
    tran (fabric_io_PAD_22, fabric_io_PAD[22]);
    tran (fabric_io_PAD_23, fabric_io_PAD[23]);
    tran (fabric_io_PAD_24, fabric_io_PAD[24]);
    tran (fabric_io_PAD_25, fabric_io_PAD[25]);
    tran (fabric_io_PAD_26, fabric_io_PAD[26]);
    tran (fabric_io_PAD_27, fabric_io_PAD[27]);

    double_wide_openframe_project_wrapper double_wide_openframe_project_wrapper (
        `ifdef USE_POWER_PINS
        .vddio,
        .vssio,
        .vccd,
        .vssd,
        .vdda,
        .vssa,
        .vdda1,
        .vssa1,
        .vccd1,
        .vssd1,
        .vdda2,
        .vssa2,
        .vccd2,
        .vssd2,
        `endif

        .gpio_in,
        .gpio_in_h,
        .gpio_out,
        .gpio_oeb,
        .gpio_inp_dis,
        .gpio_ib_mode_sel,
        .gpio_vtrip_sel,
        .gpio_slow_sel,
        .gpio_holdover,
        .gpio_analog_en,
        .gpio_analog_sel,
        .gpio_analog_pol,
        .gpio_dm0,
        .gpio_dm1,
        .gpio_dm2,
        .analog_io,
        .analog_noesd_io
    );

endmodule

`default_nettype wire
