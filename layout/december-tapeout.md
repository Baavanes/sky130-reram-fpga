# December tapeout wrapper layout

This build uses wrapper RTL commit `6d83aef2a885d17dcb088774a09340166aeb25ca`, the pinned ReRAM IP commit `42f3ef9350f88982aaf2a7585f78a132b7e7c25a`, and SKY130A PDK revision `2fdf40d5736413bb321c31418462aefc17b919b8`. The top cell is `double_wide_openframe_project_wrapper`. The GDS SHA-256 is `d03e59da0469d722a2be8f7dc7c367d0993cf5bd036d6fc658f0036d11a43cbf`.

The GDS, LEF, DEF, and OpenDB views share 52 met3 access points on 14 supply and ground nets. The GDS pin shapes (`70/16`) and labels (`70/5`) lie on existing metal (`70/20`) and match the [ChipFoundry pin template](../librelane/pin_template_new.def). OpenROAD 26Q4 exported both the LEF and DEF from the updated routed database.

| View | File |
|---|---|
| GDS | [Wrapper GDS](double_wide_openframe_project_wrapper.gds) |
| ChipFoundry full-chip layout with ReRAM black boxes | [caravel_2612081a.oas](caravel_2612081a.oas) (KLayout compression level 10) |
| GPIO | [Directions and output enables (PDF)](../documents/DW_OpenFrame_ReRAM_GPIO_Directions.pdf) |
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

- All 1,248 wrapper pin names and 2,587 pin rectangles match across the four views. The supply and ground pins have 52 rectangles on met3, 909 on met4, and 392 on met5.
- OpenROAD reproduced the LEF and DEF byte for byte after reopening the saved database. Placement, routing, and the powered Verilog netlist are unchanged.
- OpenROAD detailed routing reported zero violations, and the disconnected-pin checker passed.
- The original stream-out passed the Magic and KLayout XOR check. [Original DRC report](verification/december-tapeout.drc.lyrdb)
- The restored GDS passed KLayout DRC with zero markers across 256 rule categories. The pin and label overlap check also passed.
- The [original DEF-based LVS report](verification/december-tapeout.lvs.rpt) shows an unmatched `wbs_ack_o` pin on the ReRAM black box. For the restored GDS, Magic extracted the wrapper connections using LEF abstracts. With the complete 282-pin ReRAM declaration, including that unused output, Netgen found a unique match to the powered Verilog netlist.
- The original timing check reported zero setup and hold violations in nine corners. [Flow metrics](verification/december-tapeout.metrics.json)
- OpenROAD reports antenna violations on 28 nets. The worst timing corner reports 2,226 maximum-slew and 736 maximum-capacitance violations. The ReRAM layouts are black-box integration views. Device-level verification and foundry signoff remain open. [Antenna report](verification/december-tapeout.antenna.rpt)

The LibreLane run used inward pin extensions on the ChipFoundry template, protected the analog nets from digital buffering, and seeded the verified analog routes and power-pad feeds before signal routing. The two temporary met5 routing blockages were removed from the post-route database before IR-drop analysis. [Run configuration](../librelane/config.dw-inward.yaml) · [Pin template](../librelane/pin_template_inward_access.def)

The earlier integration GDS and its corresponding report are available in [the previous layout revision](https://github.com/Baavanes/sky130-reram-fpga/tree/795b41ab3a84154ec0bcb052f60deea425bd2514/layout).
