# December tapeout wrapper layout

This build uses wrapper RTL commit `6d83aef2a885d17dcb088774a09340166aeb25ca`, the pinned ReRAM IP commit `42f3ef9350f88982aaf2a7585f78a132b7e7c25a`, and SKY130A PDK revision `2fdf40d5736413bb321c31418462aefc17b919b8`. The top cell is `double_wide_openframe_project_wrapper`. The GDS SHA-256 is `acb4a317eeb0462082e49719878cacc46bbe5c2b8de7d3014b60dc343179397c`.

| View | File |
|---|---|
| GDS | [Wrapper GDS](double_wide_openframe_project_wrapper.gds) |
| LEF | [Wrapper LEF](double_wide_openframe_project_wrapper.lef) |
| DEF | [Routed DEF](double_wide_openframe_project_wrapper.def) |
| OpenDB | [Gzip-compressed routed database](double_wide_openframe_project_wrapper.odb.gz) |
| Verilog | [Netlists and header](netlist/) |
| Liberty | [Nine timing corners](lib/) |
| Constraints | [Post-route SDC](double_wide_openframe_project_wrapper.sdc) |

## Connectivity review

Both ReRAM macros use the direct interface and share the clock and reset from FPGA tile `X20Y6/A`. The routed database confirms the separate scan and test-mode GPIOs and the independent level-shifter source muxes. The pad assignments are in the [wrapper README](../README.md#per-macro-scan-and-level-shifter-controls). [Routed connectivity report](verification/december-tapeout.routed-connectivity.txt)

GDS extraction confirmed separate power and ground components for all 52 ChipFoundry supply-pad accesses. It also verified that each shared analog pad reaches both macros and that their met4-to-met3 landings use the preserved 0.2 × 0.2 µm via cuts. [GDS connectivity report](verification/december-tapeout.gds-connectivity.txt)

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

## Physical flow checks

- OpenROAD detailed routing reported zero violations, and the disconnected-pin checker passed.
- Magic and KLayout stream-out matched in the XOR check. Full-wrapper KLayout DRC reported zero markers with FEOL, BEOL, off-grid, and seal checks enabled. [DRC marker database](verification/december-tapeout.drc.lyrdb)
- Netgen wrapper LVS reported zero errors. The timing check reported zero setup and hold violations in nine corners. [LVS report](verification/december-tapeout.lvs.rpt) · [Flow metrics](verification/december-tapeout.metrics.json)
- OpenROAD reports antenna violations on 28 nets. The worst timing corner reports 2,226 maximum-slew and 736 maximum-capacitance violations. The ReRAM layouts are black-box integration views. Device-level verification and foundry signoff remain open. [Antenna report](verification/december-tapeout.antenna.rpt)

The LibreLane run used inward pin extensions on the ChipFoundry template, protected the analog nets from digital buffering, and seeded the verified analog routes and power-pad feeds before signal routing. The two temporary met5 routing blockages were removed from the post-route database before IR-drop analysis. [Run configuration](../librelane/config.dw-inward.yaml) · [Pin template](../librelane/pin_template_inward_access.def)

The earlier integration GDS and its corresponding report are available in [the previous layout revision](https://github.com/Baavanes/sky130-reram-fpga/tree/795b41ab3a84154ec0bcb052f60deea425bd2514/layout).
