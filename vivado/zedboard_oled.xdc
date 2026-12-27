# ZedBoard XC7Z020. Pin reference:
# https://github.com/Digilent/Zedboard-OLED/blob/master/src/constraints/zedboard_master.xdc
set_property PACKAGE_PIN Y9   [get_ports clk]
set_property PACKAGE_PIN T22  [get_ports init_done]
set_property PACKAGE_PIN U10  [get_ports oled_dc]
set_property PACKAGE_PIN U9   [get_ports oled_res]
set_property PACKAGE_PIN AB12 [get_ports oled_sclk]
set_property PACKAGE_PIN AA12 [get_ports oled_sdin]
set_property PACKAGE_PIN U11  [get_ports oled_vbat]
set_property PACKAGE_PIN U12  [get_ports oled_vdd]
set_property IOSTANDARD LVCMOS33 [get_ports {clk init_done oled_dc oled_res oled_sclk oled_sdin oled_vbat oled_vdd}]
create_clock -name clk -period 10.000 [get_ports clk]
