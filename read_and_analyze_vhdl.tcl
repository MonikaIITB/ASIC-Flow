#libraries.

define_design_lib default -path [pwd]/work
define_design_lib aHiR_ieee_proposed -path ./work/aHiR_ieee_proposed
define_design_lib ahir -path ./work/ahir


# vhdl files.

analyze -format vhdl -library aHiR_ieee_proposed ./vhdl_libs/aHiR_ieee_proposed.vhdl
analyze -format vhdl -library ahir ./vhdl_files/ahirForAsic.umc65.vhdl
analyze -format vhdl -library work ./vhdl_files/ee_1_chip_core.vhdl
analyze -format vhdl -library work ./vhdl_files/ee_1_chip.vhdl

