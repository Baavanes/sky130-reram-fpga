# December tapeout wrapper layout

The integration file is [double_wide_openframe_project_wrapper.gds](double_wide_openframe_project_wrapper.gds),
the GDS uploaded in commit `f7528ad`. Its top cell is
`double_wide_openframe_project_wrapper` and its SHA-256 is
`f21d0b8bac41c7562f978e1dbeaf3116fd3040535268b617e4e6133b203db33b`.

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

The [earlier VCC_SNEAK bundle](vcc-sneak/README.md) contains the routed DEF
and verification reports for the previous layout. A matching routed DEF,
device-level LVS, and foundry DRC results for the uploaded GDS are pending.
