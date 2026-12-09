MAKEFILE_DIR := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

PDK ?= sky130A

# Get the fabric names
FABRICS :=  $(patsubst fabrics/%,%,$(wildcard fabrics/*)) 

FABRICS_OPENROAD := $(addsuffix -openroad,$(FABRICS))
FABRICS_KLAYOUT := $(addsuffix -klayout,$(FABRICS))
FABRICS_COPY := $(addsuffix -copy,$(FABRICS))

all: $(FABRICS)
.PHONY: all

clone-pdk:
	ciel enable --pdk sky130A 2fdf40d5736413bb321c31418462aefc17b919b8
.PHONY: clone-pdk

$(FABRICS):
	librelane --pdk ${PDK} ${OPTS} fabrics/$@/config.yaml --save-views-to fabrics/$@/macro/${PDK}/
.PHONY: $(FABRICS)

$(FABRICS_OPENROAD):
	librelane --pdk ${PDK} ${OPTS} fabrics/$(subst -openroad,,$@)/config.yaml --last-run --flow OpenInOpenROAD
.PHONY: $(FABRICS_OPENROAD)

$(FABRICS_KLAYOUT):
	librelane --pdk ${PDK} ${OPTS} fabrics/$(subst -klayout,,$@)/config.yaml --last-run --flow OpenInKLayout
.PHONY: $(FABRICS_KLAYOUT)

$(FABRICS_COPY):
	# Copy fabric database
	mkdir -p user_designs/fabrics/$(subst -copy,,$@)/macro/${PDK}/
	cp -R fabrics/$(subst -copy,,$@)/macro/${PDK}/fabulous/ user_designs/fabrics/$(subst -copy,,$@)/macro/${PDK}/
	cp fabrics/$(subst -copy,,$@)/constraints.pcf user_designs/fabrics/$(subst -copy,,$@)/constraints.pcf
.PHONY: $(FABRICS_COPY)

test-openframe-controls:
	@set -eu; \
	output=$$(mktemp); \
	trap 'rm -f "$$output"' EXIT; \
	iverilog -g2012 -i -s openframe_reram_controls_tb -o "$$output" \
	  tb/standalone/openframe_reram_controls_tb.sv src/*.v src/*.sv \
	  ip/fabric_config/*.sv ip/fabric_spi/*.sv \
	  ip/sky130_bmlabs_reram/verilog/behavioral/sky130_bmlabs_reram__cim32x32.sv; \
	vvp "$$output"
.PHONY: test-openframe-controls

librelane:
	librelane librelane/config.yaml --pdk ${PDK} --save-views-to macro/
.PHONY: librelane

librelane-condensed:
	librelane librelane/config.yaml --pdk ${PDK} --save-views-to macro/ --condensed
.PHONY: librelane-condensed

librelane-openroad:
	librelane librelane/config.yaml --pdk ${PDK} --last-run --flow OpenInOpenROAD
.PHONY: librelane

librelane-klayout:
	librelane librelane/config.yaml --pdk ${PDK} --last-run --flow OpenInKLayout
.PHONY: librelane

librelane-copy:
	# Copy GDS and LEF
	cp macro/gds/${TOP}.gds gds/${TOP}.gds
	cp macro/lef/${TOP}.lef lef/${TOP}.lef
.PHONY: librelane-copy
