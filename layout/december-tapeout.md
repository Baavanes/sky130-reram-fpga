# December tapeout wrapper layout

The integration file is [double_wide_openframe_project_wrapper.gds](double_wide_openframe_project_wrapper.gds),
the GDS uploaded in commit `f7528ad`. Its top cell is
`double_wide_openframe_project_wrapper` and its SHA-256 is
`f21d0b8bac41c7562f978e1dbeaf3116fd3040535268b617e4e6133b203db33b`.

This GDS predates the independent scan pads and level-shifter source muxes
in the current wrapper RTL. The checks below apply to the uploaded GDS.

## Connectivity review

KLayout connectivity tracing followed the wrapper metal, via cuts, and
buffer and tie-cell pins to the ReRAM and FPGA macro terminals. Both ReRAM
instances matched the following pad map.

| Pad | ReRAM pin |
|---|---|
| `analog_io[45]` | `Iref` |
| `analog_io[46]` | `Vcc_read` |
| `analog_io[47]` | `Vcomp` |
| `analog_io[48]` | `Bias_comp2` |
| `analog_io[49]` | `Vcc_wl_read` |
| `analog_io[50]` | `Vcc_wl_set` |
| `analog_io[51]` | `Vbias` |
| `analog_io[52]` | `Vcc_wl_reset` |
| `analog_io[53]` | `Vcc_set` |
| `analog_io[54]` | `dc_bias` |
| `analog_io[55]` | `VCC_SNEAK` |
| `analog_io[56]` | `Vbias_res` |

The review matched 154 FPGA-connected pin bits and 77 tie-low bits per
ReRAM instance. Both receive their clocks and resets from the FPGA tile
`X20Y6` through the wrapper buffers. The supply connections match
`PDN_MACRO_CONNECTIONS` in [the LibreLane config](../librelane/config.yaml).

## OpenLane DRC

OpenLane 2.3.10 with SKY130A PDK revision
`2fdf40d5736413bb321c31418462aefc17b919b8` reported zero markers on
the exact GDS checksum above. The run enabled FEOL, BEOL, off-grid, and seal
checks with `sky130A_mr.drc`. The
[KLayout report](verification/december-tapeout.drc.lyrdb) contains the result.

The [earlier VCC_SNEAK bundle](vcc-sneak/README.md) contains the routed DEF
and reports for the previous layout. The uploaded GDS uses black-box ReRAM
layouts. Its matching routed DEF, device-level LVS, and foundry signoff
remain pending.
