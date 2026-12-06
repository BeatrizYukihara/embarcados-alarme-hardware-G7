
## =========================================================
## RESTRICOES - SENSOR MICROFONE KY-038
## Placa: Basys 3 - Artix-7
## Clock: 100 MHz
## =========================================================

## CLOCK PRINCIPAL - 100 MHz
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0 5} [get_ports clk]

## ENTRADA DO MICROFONE - Pmod A15
set_property PACKAGE_PIN A15 [get_ports som]
set_property IOSTANDARD LVCMOS33 [get_ports som]

## LED LD0 - INDICADOR DE EVENTO
set_property PACKAGE_PIN U16 [get_ports led]
set_property IOSTANDARD LVCMOS33 [get_ports led]
