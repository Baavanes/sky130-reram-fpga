# sky130 ReRAM FPGA

A FABulous FPGA with ReRAM primitives for CIM (Compute in Memory) in a double-wide OpenFrame padframe designed by Leo Moser.

This design was developed in collaboration with BM Labs, with the tapeout sponsored in part by ChipFoundry.

<div align="center">
  <table>
    <tr>
      <td align="center"><img src="img/logos/bm-lab-logo-white.jpg" alt="BM LABS Logo" width="200"/></td>
      <td align="center"><img src="img/logos/chip_foundry_logo.png" alt="ChipFoundry Logo" width="200"/></td>
    </tr>
  </table>
</div>

## Repository contents

| Path | Contents |
|---|---|
| [`src/`](src/) | OpenFrame wrapper, FPGA configuration controller, and RTL wiring for both ReRAM macros |
| [`fabrics/`](fabrics/) | FABulous fabric definitions and routing constraints |
| [`ip/`](ip/) | Tile definitions, configuration logic, and pinned FABulous and BM Labs ReRAM submodules |
| [`user_designs/`](user_designs/) | Synthesizable FPGA examples, including the two-macro SET/RESET smoke test |
| [`tb/`](tb/) | Fabric, chip, and standalone regressions |
| [`librelane/`](librelane/) | Physical flow configuration, pad template, and power routing setup |
| [`layout/`](layout/) | Routed wrapper views, connectivity checks, and signoff reports |
| [`documents/`](documents/) | [ReRAM GPIO directions, output enables (OEB), and drive modes (PDF)](documents/DW_OpenFrame_ReRAM_GPIO_Directions.pdf) |

**Layout status.** The wrapper GDS includes all 52 met3 supply and ground
access points, independent scan and TM pins, and a level-shifter mux for
each ReRAM macro. Detailed routing, KLayout DRC, and wrapper LVS passed.
Antenna, slew, capacitance, and fanout violations remain open for signoff.
[Wrapper views and verification](layout/december-tapeout.md).

## FPGA resources

The FPGA fabric provides the following primitives.

|    Primitive    | Available |                          Description                         |
|:---------------:|:---------:|:------------------------------------------------------------:|
| FABULOUS_LC     | 2160      | Logic cell with LUT4+FF and carry-chain.                     |
| IOBUF           | 36        | Fabric I/O sites, of which 28 connect to general-purpose OpenFrame pads. |
| RAM_32x4_2R_1W  | 36        | Memory with two read ports and one write port (32x4).        |
| RERAM_CIM_32x32 | 2         | CIM ReRAM primitives with 32x32 bits.                        |
| MACC_8x8_20     | 18        | Multiply accumulate (8-bit multiplication, 20-bit addition). |
| GBUF            | 4         | Global buffer to supply clock, reset and enable to the LCs.  |
| SYS_RESET       | 1         | Can be used to reset the design after configuration.         |

## FPGA and ReRAM connections

The two BM Labs `sky130_bmlabs_reram__cim32x32` macros have separate FPGA
command and result buses. Macro 0 connects to `X20Y6/A` and macro 1
connects to `X20Y14/A`. Both macros share the clock and reset supplied
by `X20Y6/A`. The top wrapper ties `interface_sel` low on both macros,
selecting the direct interface.

| GPIO | Wrapper function |
|---|---|
| 0, 1 | FPGA configuration clock and active-low reset |
| 2–5 | Configuration SPI SCLK, CS_N, MOSI, and MISO |
| 6–8 | SPI mode select, configuration busy, and configured status |
| 9–36 | General-purpose fabric I/O |
| 37–44, 57–58 | Dedicated ReRAM scan and test-mode controls |
| 45–56 | Analog biases and programming rails shared by both ReRAM macros |
| 59–62 | Independent ReRAM level-shifter GPIO data and mux selects |

The [analog pad map](layout/december-tapeout.md#connectivity-review) lists
all 12 shared signals. It includes `VCC_SNEAK` on GPIO 55 and
`Vbias_res` on GPIO 56, the nominal 2.5 V shutdown pull-up bias.

### Per-macro scan and level-shifter controls

| Signal | Macro 0 | Macro 1 |
|---|---|---|
| `ScanInCC` input | GPIO 37 | GPIO 42 |
| `ScanInDL` input | GPIO 38 | GPIO 43 |
| `ScanInDR` input | GPIO 39 | GPIO 44 |
| `ScanOutCC` output | GPIO 40 | GPIO 57 |
| `TM` input | GPIO 41 | GPIO 58 |
| GPIO level-shifter control input | GPIO 59 | GPIO 61 |
| Level-shifter source select input | GPIO 60 | GPIO 62 |
| FPGA level-shifter control source | `X0Y18/A` | `X0Y18/B` |

Each source-select GPIO picks its own mux input. A low select uses the
GPIO control input, and a high select uses the corresponding FPGA output.
Drive the selected control high to enable the level shifters or low to
disable them. When the FPGA source is selected, the mux sends `0` while
the fabric is unconfigured or the corresponding FPGA output is disabled.
To control the level shifters from FPGA user RTL, constrain two outputs
to the internal sites in the table.

```text
set_io levelsh_macro0 X0Y18/A
set_io levelsh_macro1 X0Y18/B
```

### Running the ReRAM smoke design

The smoke design selects macro 0 or 1 with GPIO 11 and starts with a pulse
on GPIO 10. It issues SET and RESET to row 2, column 1 and consumes the
automatic readback after each command. See the
[smoke design pinout and run instructions](tb/standalone/README.md#reram-direct-interface-smoke-test).

The `classic_fabric_reram` fabric uses
[FABulous tiles](https://github.com/mole99/fabulous-tiles) and is built
with the [LibreLane FABulous plugin](https://github.com/mole99/librelane_plugin_fabulous).

## Requirements

> [!NOTE]
> Make sure to clone the repository with submodules!
>
>```console
>git clone --recurse-submodules <url>.git
>```
> or initialize the submodules after cloning:
>
>```console
> git submodule update --init --recursive
>```

For information on installing Nix with the FOSSi Foundation cache, please refer to the LibreLane documentation: https://librelane.readthedocs.io/en/stable/installation/nix_installation/index.html

## Stitch the Fabric

As a prerequisite make sure that the tiles for the tile library that you are using have been implemented in `ip/fabulous-tiles`.
If that is the case, you can proceed by enabling a Nix shell with LibreLane in this repository:

```
nix-shell
```

In order to implement the FPGA fabric, run:

```
make classic_fabric_reram
```

After implementing the fabric, append `-openroad` or `-klayout` to the fabric target to open it in the corresponding viewer.
For example, to view `classic_fabric_reram` in OpenROAD, run: `make classic_fabric_reram-openroad`.

Copy the implemented fabric files into `user_designs/` before building a bitstream.

```
make classic_fabric_reram-copy
```

## Implement the User Designs

See [User Designs](user_designs/README.md) for bitstream build commands.
Run the wrapper control regression from the repository root with
`nix develop --command make test-openframe-controls`.

## Simulate the Fabric

After you have generated the bitstreams for the user designs you can simulate the fabric.
You will again need the Nix shell from the root of this repository.

Again, use `PDK`, `FABRIC` and `TILE_LIBRARY` accordingly.

There are two ways to simulate the fabric:

#### RTL "Emulation"

In this case, "emulation" means that we simulate the fabric, however, without uploading the bitstream.
The configuration bits of the fabric are already initialized with the user design bitstream.
This has the benefit that simulation is much faster: no need to upload the bitstream and the Verilog simulator can prune dead branches. However, the disadvantage is that only a single user design can be run per simulation.

Set `EMULATION` to the user design name to emulate it.

```sh
export EMULATION=counter
```

Then, run the simulation using cocotb:

```
cd tb; python3 fabric_tb.py
```

#### RTL Simulation

To start the RTL simulation, simply run cocotb:

```
cd tb; python3 fabric_tb.py
```

And it will run all available test cases for the selected fabric and tile library.

## Copyright & License

© 2026 Leo Moser

Apache License, version 2.0.
