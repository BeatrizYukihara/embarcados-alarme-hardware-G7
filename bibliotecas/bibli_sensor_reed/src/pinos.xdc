
## =========================================================
## RESTRICOES DE PINOS - SENSOR_MAGNETICO
## Placa: Basys 3 - Artix-7
## Clock: 100 MHz
## Sensor: Reed Switch Magnetico
## =========================================================

## =========================================================
## CLOCK PRINCIPAL
## =========================================================
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0 5} [get_ports clk]


## =========================================================
## ENTRADA DO SENSOR MAGNETICO
## =========================================================

## JA1 - SAIDA DIGITAL DO REED SWITCH
set_property PACKAGE_PIN J1 [get_ports reed]
set_property IOSTANDARD LVCMOS33 [get_ports reed]


## =========================================================
## SAIDA - LED
## =========================================================

## LD0 - INDICADOR DE EVENTO
set_property PACKAGE_PIN U16 [get_ports led]
set_property IOSTANDARD LVCMOS33 [get_ports led]
