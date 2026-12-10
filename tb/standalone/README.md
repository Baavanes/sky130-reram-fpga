# Standalone simulations

These tests exercise the FPGA user design and the OpenFrame control wiring
with behavioral models.

## OpenFrame control wiring

Run the Icarus Verilog wrapper test from the repository root after
initializing submodules.
It drives the FPGA-side endpoints directly, checks all mux combinations
and verifies the separate scan GPIOs, pad modes, common clock and reset,
and common analog connections at the two macro instances.

```sh
nix develop --command make test-openframe-controls
```

## ReRAM direct-interface smoke test

Initialize the repository submodules first. The test compiles the authoritative
BM Labs behavioral model directly from
`ip/sky130_bmlabs_reram/verilog/behavioral/sky130_bmlabs_reram__cim32x32.sv`;
it does not keep a duplicate model under `tb/`.

```console
git submodule update --init --recursive
```

First synthesize the user design from the repository's root Nix shell:

```console
cd user_designs/designs/classic/reram_cim_32x32_direct_smoke
make synth
```

Then run the synthesized-design cocotb test:

```console
cd ../../../../tb/standalone
python3 reram_cim_32x32_direct_smoke.py
```

To run synthesis, place-and-route, bitstream generation, and hex conversion,
use the dedicated user-design shell from the repository root:

```console
cd user_designs
nix-shell --run 'cd designs/classic/reram_cim_32x32_direct_smoke && make all'
```

For a quicker pre-synthesis check of the same controller and behavioral model:

```console
DESIGN_VIEW=rtl python3 reram_cim_32x32_direct_smoke.py
```

The smoke bitstream places macro 0 at `X20Y6/A` and macro 1 at `X20Y14/A`.
The same fabric clock and reset drive both primitives, with `X20Y6/A`
supplying both hard macros. Set GPIO 11 to 0 for macro 0 or 1 for macro 1,
then pulse GPIO 10 high for at least two clock cycles. The controller
samples selection while idle and holds it through completion. To run again,
assert the active-high reset on GPIO 12 and let selection settle before starting.
For the current wrapper, drive both `TM` inputs low on GPIOs 41 and 58.
Drive GPIOs 60 and 62 low to select GPIO control. Drive GPIOs 59 and 61
high to enable both macros' level shifters.

| GPIO | Smoke design signal |
|---|---|
| 9 | Clock |
| 10 | Start |
| 11 | Macro select |
| 12 | Active-high reset |
| 13â€“16 | Busy, done, pass, fail |
| 17â€“19 | Accepted command count |
| 20â€“22 | Result count |
| 23â€“24 | SET result mode |
| 25â€“29 | SET result column |
| 30â€“31 | RESET result mode |
| 32â€“36 | RESET result column |

The `fail` GPIO reports failure. The detailed failure code is available
inside the controller in RTL simulation.

The test runs on each macro. It sends SET to row 2, column 1, checks and
consumes its automatic readback, then does the same for RESET. It also
changes the board selection during the sequence and checks that the
target stays selected through completion.

The supplied controller originally used asynchronous reset. The integrated
copy uses synchronous reset because the FABulous logic-cell library cannot map
asynchronous-reset flip-flops.

The current FPGA primitive exposes `ERROR0` and `ERROR1`, while the BM Labs
behavioral model has a three-bit error code. This SET/RESET smoke test still
detects its relevant failures through `ERROR_VALID` and the two exposed bits,
but preserving every three-bit code (notably `3'b100` and `3'b101`) requires a
separate primitive/tile-interface update.

The smoke design with the new GPIO allocation passed RTL and
synthesized-design simulation for both macros. Yosys and nextpnr built the
bitstream with both ReRAM primitives at their assigned sites.

## December tapeout baseline verification

Yosys 0.70 and nextpnr placed the two ReRAM primitives at their assigned
sites and generated a 35,304-byte bitstream with SHA-256
`8271e5c8b07f6b5b1a41856c84b3c3d7717915146a618fbdc00b04e4387806aa`.
The RTL and synthesized-design smoke tests passed for both selections.
A programmed-fabric simulation fed this bitstream to `fabric_config`
and checked both SET/RESET sequences. Command counts were 2/0 after
selecting macro 0 and 2/2 after subsequently selecting macro 1. This
test used the behavioral ReRAM models at the hard-macro boundaries.
