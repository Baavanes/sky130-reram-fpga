// FPGA and ReRAM user area for the 63-GPIO double-wide OpenFrame slot.

`default_nettype none

module double_wide_openframe_project_wrapper #(
    parameter NUM_IOS = 63
)(
`ifdef USE_POWER_PINS
    inout wire vddio,
    inout wire vssio,
    inout wire vccd,
    inout wire vssd,
    inout wire vdda,
    inout wire vssa,
    inout wire vdda1,
    inout wire vssa1,
    inout wire vccd1,
    inout wire vssd1,
    inout wire vdda2,
    inout wire vssa2,
    inout wire vccd2,
    inout wire vssd2,
`endif

    // Frame power-on / master reset
    input  porb_h,      // power-on reset, sense inverted, 3.3V domain
    input  por_l,       // power-on reset, noninverted, 1.8V domain
    input  porb_l,      // power-on reset, sense inverted, 1.8V domain
    input  resetb_h,    // master reset, sense inverted, 3.3V domain
    input  resetb_l,    // master reset, sense inverted, 1.8V domain

    // User project ID, programmed in the frame's user_id_programming block
    input  [31:0] mask_rev,

    // GPIO data (gpio_in_h is 3.3V domain; everything else is 1.8V)
    input  [NUM_IOS-1:0] gpio_in,
    input  [NUM_IOS-1:0] gpio_in_h,
    input  [NUM_IOS-1:0] gpio_loopback_one,
    input  [NUM_IOS-1:0] gpio_loopback_zero,
    output [NUM_IOS-1:0] gpio_out,
    output [NUM_IOS-1:0] gpio_oeb,
    output [NUM_IOS-1:0] gpio_inp_dis,
    
    // GPIO pad configuration (see sky130_fd_io__gpiov2)
    output [NUM_IOS-1:0] gpio_ib_mode_sel,
    output [NUM_IOS-1:0] gpio_vtrip_sel,
    output [NUM_IOS-1:0] gpio_slow_sel,
    output [NUM_IOS-1:0] gpio_holdover,
    output [NUM_IOS-1:0] gpio_analog_en,
    output [NUM_IOS-1:0] gpio_analog_sel,
    output [NUM_IOS-1:0] gpio_analog_pol,
    output [NUM_IOS-1:0] gpio_dm0,
    output [NUM_IOS-1:0] gpio_dm1,
    output [NUM_IOS-1:0] gpio_dm2,

    inout  wire [NUM_IOS-1:0] analog_io,
    inout  wire [NUM_IOS-1:0] analog_noesd_io
);

    wire fpga_clk_i;
    wire fpga_rst_ni;

    wire fpga_sclk_i;
    wire fpga_sclk_o;
    wire fpga_sclk_en_o;
          
    wire fpga_cs_n_i;
    wire fpga_cs_n_o;
    wire fpga_cs_n_en_o;
          
    wire fpga_mosi_i;
    wire fpga_mosi_o;
    wire fpga_mosi_en_o;
          
    wire fpga_miso_i;
    wire fpga_miso_o;
    wire fpga_miso_en_o;

    wire fpga_mode_i;
    wire fpga_config_busy_o;
    wire fpga_config_configured_o;

    localparam integer FABRIC_GPIO_COUNT = 28;
    localparam integer RERAM0_SCAN_OUT_GPIO = 40;
    localparam integer RERAM1_SCAN_OUT_GPIO = 57;
    localparam integer RERAM0_FPGA_LEVELSH_IO = 34; // X0Y18/A
    localparam integer RERAM1_FPGA_LEVELSH_IO = 35; // X0Y18/B

    wire [35:0] fabric_io_in_i;
    wire [35:0] fabric_io_out_o;
    wire [35:0] fabric_io_oe_o;
    wire [1:0] reram_scan_out_cc;
    wire [1:0] reram_levelsh_fpga;
    wire [1:0] reram_levelsh_enable;

    // GPIO selects the active-high enable source for each macro independently. A fabric output
    // can drive its mux once the bitstream has enabled that output.
    assign reram_levelsh_fpga[0] = fpga_config_configured_o &&
                                   fabric_io_oe_o[RERAM0_FPGA_LEVELSH_IO] &&
                                   fabric_io_out_o[RERAM0_FPGA_LEVELSH_IO];
    assign reram_levelsh_fpga[1] = fpga_config_configured_o &&
                                   fabric_io_oe_o[RERAM1_FPGA_LEVELSH_IO] &&
                                   fabric_io_out_o[RERAM1_FPGA_LEVELSH_IO];
    assign reram_levelsh_enable[0] = gpio_in[60] ? reram_levelsh_fpga[0] : gpio_in[59];
    assign reram_levelsh_enable[1] = gpio_in[62] ? reram_levelsh_fpga[1] : gpio_in[61];

    // gpio_in
  
    assign fpga_clk_i  = gpio_in[0];
    assign fpga_rst_ni = gpio_in[1];

    assign fpga_sclk_i = gpio_in[2];
    assign fpga_cs_n_i = gpio_in[3];
    assign fpga_mosi_i = gpio_in[4];
    assign fpga_miso_i = gpio_in[5];

    assign fpga_mode_i = gpio_in[6];
    
    assign fabric_io_in_i = {8'b0, gpio_in[36:9]};

    // gpio_out
    
    assign gpio_out[0] = '0;
    assign gpio_out[1] = '0;
    
    assign gpio_out[2] = fpga_sclk_o;
    assign gpio_out[3] = fpga_cs_n_o;
    assign gpio_out[4] = fpga_mosi_o;
    assign gpio_out[5] = fpga_miso_o;
    
    assign gpio_out[6] = '0;
    
    assign gpio_out[7] = fpga_config_busy_o;
    assign gpio_out[8] = fpga_config_configured_o;
    
    assign gpio_out[36:9] = fabric_io_out_o[FABRIC_GPIO_COUNT-1:0];

    // gpio_oeb

    assign gpio_oeb[0] = '1;
    assign gpio_oeb[1] = '1;
    
    assign gpio_oeb[2] = ~fpga_sclk_en_o;
    assign gpio_oeb[3] = ~fpga_cs_n_en_o;
    assign gpio_oeb[4] = ~fpga_mosi_en_o;
    assign gpio_oeb[5] = ~fpga_miso_en_o;
    
    assign gpio_oeb[6] = '1;
    
    assign gpio_oeb[7] = '0;
    assign gpio_oeb[8] = '0;
    
    assign gpio_oeb[36:9] = ~fabric_io_oe_o[FABRIC_GPIO_COUNT-1:0];

    // dm = 001 input, 110 output
    
    wire [2:0] gpio_dm [NUM_IOS];
    
    assign gpio_dm[0] = 3'b001;
    assign gpio_dm[1] = 3'b001;
    
    assign gpio_dm[2] = fpga_sclk_en_o ? 3'b110 : 3'b001;
    assign gpio_dm[3] = fpga_cs_n_en_o ? 3'b110 : 3'b001;
    assign gpio_dm[4] = fpga_mosi_en_o ? 3'b110 : 3'b001;
    assign gpio_dm[5] = fpga_miso_en_o ? 3'b110 : 3'b001;
    
    assign gpio_dm[6] = 3'b001;
    
    assign gpio_dm[7] = 3'b110;
    assign gpio_dm[8] = 3'b110;
    
    generate
    for (genvar i = 9; i < 37; i++) begin : gen_fabric_gpio
        assign gpio_dm[i] = fabric_io_oe_o[i-9] ? 3'b110 : 3'b001;
    end
    for (genvar i = 37; i < NUM_IOS; i++) begin : gen_dedicated_gpio
        localparam IS_ANALOG = (i >= 45 && i <= 56);
        localparam IS_RERAM0_SCAN_OUT = (i == RERAM0_SCAN_OUT_GPIO);
        localparam IS_RERAM1_SCAN_OUT = (i == RERAM1_SCAN_OUT_GPIO);

        if (IS_RERAM0_SCAN_OUT || IS_RERAM1_SCAN_OUT) begin : gen_scan_output
            assign gpio_out[i] = reram_scan_out_cc[IS_RERAM1_SCAN_OUT];
            assign gpio_oeb[i] = 1'b0;
            assign gpio_dm[i] = 3'b110;
            assign gpio_inp_dis[i] = 1'b1;
        end else begin : gen_input
            assign gpio_out[i] = 1'b0;
            assign gpio_oeb[i] = 1'b1;
            assign gpio_dm[i] = IS_ANALOG ? 3'b000 : 3'b001;
            assign gpio_inp_dis[i] = IS_ANALOG;
        end
    end
    endgenerate
    
    generate
    for (genvar i=0; i<NUM_IOS; i++) begin
        assign gpio_dm0[i] = gpio_dm[i][0];
        assign gpio_dm1[i] = gpio_dm[i][1];
        assign gpio_dm2[i] = gpio_dm[i][2];
    end
    endgenerate

    assign gpio_inp_dis[36:0] = '0;

    assign gpio_ib_mode_sel = {NUM_IOS{1'b0}};
    assign gpio_vtrip_sel   = {NUM_IOS{1'b0}};
    assign gpio_slow_sel    = {NUM_IOS{1'b0}};
    assign gpio_holdover    = {NUM_IOS{1'b0}};
    assign gpio_analog_en   = {NUM_IOS{1'b0}};
    assign gpio_analog_sel  = {NUM_IOS{1'b0}};
    assign gpio_analog_pol  = {NUM_IOS{1'b0}};
    
    chip_core chip_core (
      // FPGA
      .fpga_clk_i     (fpga_clk_i),
      .fpga_rst_ni    (fpga_rst_ni),

      .fpga_sclk_i    (fpga_sclk_i),
      .fpga_sclk_o    (fpga_sclk_o),
      .fpga_sclk_en_o (fpga_sclk_en_o),
      
      .fpga_cs_n_i    (fpga_cs_n_i),
      .fpga_cs_n_o    (fpga_cs_n_o),
      .fpga_cs_n_en_o (fpga_cs_n_en_o),
      
      .fpga_mosi_i    (fpga_mosi_i),
      .fpga_mosi_o    (fpga_mosi_o),
      .fpga_mosi_en_o (fpga_mosi_en_o),
      
      .fpga_miso_i    (fpga_miso_i),
      .fpga_miso_o    (fpga_miso_o),
      .fpga_miso_en_o (fpga_miso_en_o),

      // FPGA config mode
      // if mode == 0: SPI controller
      // if mode == 1: SPI receiver
      .fpga_mode_i              (fpga_mode_i),
      .fpga_config_busy_o       (fpga_config_busy_o),
      .fpga_config_configured_o (fpga_config_configured_o),

      // I/Os FPGA
      .fabric_io_in_i     (fabric_io_in_i),
      .fabric_io_out_o    (fabric_io_out_o),
      .fabric_io_oe_o     (fabric_io_oe_o),
      
      // Both macros use the direct interface. Scan and TM are per macro.
      .reram_interface_sel_i   (1'b0),
      .reram_levelsh_enable_i  (reram_levelsh_enable),
      .reram_scan_in_cc_i      ({gpio_in[42], gpio_in[37]}),
      .reram_scan_in_dl_i      ({gpio_in[43], gpio_in[38]}),
      .reram_scan_in_dr_i      ({gpio_in[44], gpio_in[39]}),
      .reram_scan_out_cc_o     (reram_scan_out_cc),
      .reram_tm_i              ({gpio_in[58], gpio_in[41]}),

      // Analog pad signals are shared by both macros.
      .analog_Iref          (analog_io[45]),
      .analog_Vcc_read      (analog_io[46]),
      .analog_Vcomp         (analog_io[47]),
      .analog_Bias_comp2    (analog_io[48]),
      .analog_Vcc_wl_read   (analog_io[49]),
      .analog_Vcc_wl_set    (analog_io[50]),
      .analog_Vbias         (analog_io[51]),
      .analog_Vcc_wl_reset  (analog_io[52]),
      .analog_Vcc_set       (analog_io[53]),
      .analog_dc_bias       (analog_io[54]),
      .analog_VCC_SNEAK     (analog_io[55]),
      .analog_Vbias_res     (analog_io[56])
  );
    

endmodule

`default_nettype wire
