# VCC_SNEAK layout views

[Download the verified layout bundle](vcc-sneak-layout-views.zip).

The bundle contains the integration GDS and IP-layout GDS with the tap-cell
diffusion correction, the matching routed DEF, and the route plan and
scripts used to reproduce the updates. Pad `analog_io[55]` reaches
`VCC_SNEAK` on both ReRAM macros through two parallel routes.

OpenLane KLayout reported zero DRC markers on the bundled IP GDS.
Extracted SPICE confirmed all 22 analog pad-to-macro connections.
[Verification details](VCC_SNEAK_VERIFICATION.txt).
