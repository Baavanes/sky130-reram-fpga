# Adjust sources
RTL = reram_cim_32x32_direct_smoke.sv \
      sky130_bmlabs_reram__cim32x32_direct_smoke_controller.sv
TOP = reram_cim_32x32_direct_smoke
PCF_CONSTRAINTS = $(CURDIR)/constraints.pcf

# Yosys 0.70 can re-elaborate the parameterized ReRAM cells during the
# final hierarchy pass. Finish FABulous mapping, then check the mapped design.
SYNTH_FABULOUS_FLAGS = -run begin:check
SYNTH_CHECK = check -assert;

# Include base Makefile
include ../../../makefile.include



