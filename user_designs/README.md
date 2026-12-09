# User Designs

User designs are Verilog designs that run on the FPGA fabric.

## Requirements

Follow the installation instructions for Nix at LibreLane: https://librelane.readthedocs.io/en/stable/installation/nix_installation/index.html
This installs Nix and enables the FOSSi Foundation Nix cache.

Now, enable a Nix shell with Yosys and nextpnr:

```
nix-shell
```

## Implement the Designs

User designs are grouped under `user_designs/designs/`. The OpenFrame
wrapper exposes 28 general-purpose fabric pads on GPIOs 9 through 36.
The smoke example uses its own pin constraints for those pads. The
fabric-only examples can exercise all 36 fabric I/O sites in simulation.

To build the two-macro smoke bitstream from this directory, run
`make reram_cim_32x32_direct_smoke` in the user-design shell. For its
board connections and test commands, see the
[standalone smoke documentation](../tb/standalone/README.md#reram-direct-interface-smoke-test).

To build all user designs, run:

```
make all
```

To build individual user designs, select by name:

```
make counter
```

The following Make targets are available:

```
make counter-clean
make counter-synth
make counter-pnr
make counter-bit
make counter-hex
```

You can also enter the individual design directories and run make from there:

```
Commands:
 synth           ... Synthesize the user design
 pnr             ... Run Place and Route
 bitstream       ... Generate the bitstream
 clean           ... Delete all generated files
 help            ... Show this help message
```
