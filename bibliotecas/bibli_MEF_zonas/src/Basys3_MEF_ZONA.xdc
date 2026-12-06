
## =====================================================================
## Basys 3 - Bancada da MEF_ZONA
## Nomes funcionais das entradas e saidas
## =====================================================================

## CLOCK - 100 MHz
set_property PACKAGE_PIN W5 [get_ports CLK100MHZ]
set_property IOSTANDARD LVCMOS33 [get_ports CLK100MHZ]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports CLK100MHZ]


## =====================================================================
## ENTRADAS - CHAVES
## =====================================================================

## SW0 - ZONA_HABILITADA
set_property PACKAGE_PIN V17 [get_ports ZONA_HABILITADA]
set_property IOSTANDARD LVCMOS33 [get_ports ZONA_HABILITADA]

## SW1 - CENTRAL
set_property PACKAGE_PIN V16 [get_ports CENTRAL]
set_property IOSTANDARD LVCMOS33 [get_ports CENTRAL]

## SW2 - ARM_ACEITO
set_property PACKAGE_PIN W16 [get_ports ARM_ACEITO]
set_property IOSTANDARD LVCMOS33 [get_ports ARM_ACEITO]

## SW3 - DIAGNOSTICO_OK
set_property PACKAGE_PIN W17 [get_ports DIAGNOSTICO_OK]
set_property IOSTANDARD LVCMOS33 [get_ports DIAGNOSTICO_OK]

## SW4 - SENSOR_R
set_property PACKAGE_PIN W15 [get_ports SENSOR_R]
set_property IOSTANDARD LVCMOS33 [get_ports SENSOR_R]

## SW5 - SENSOR_U
set_property PACKAGE_PIN V15 [get_ports SENSOR_U]
set_property IOSTANDARD LVCMOS33 [get_ports SENSOR_U]

## SW6 - FALHA
set_property PACKAGE_PIN W14 [get_ports FALHA]
set_property IOSTANDARD LVCMOS33 [get_ports FALHA]

## SW7 - RECONHECE_DEG
set_property PACKAGE_PIN W13 [get_ports RECONHECE_DEG]
set_property IOSTANDARD LVCMOS33 [get_ports RECONHECE_DEG]

## SW8 - MODO_TESTE
set_property PACKAGE_PIN V2 [get_ports MODO_TESTE]
set_property IOSTANDARD LVCMOS33 [get_ports MODO_TESTE]

## SW9 - INJECAO_R
set_property PACKAGE_PIN T3 [get_ports INJECAO_R]
set_property IOSTANDARD LVCMOS33 [get_ports INJECAO_R]

## SW10 - INJECAO_U
set_property PACKAGE_PIN T2 [get_ports INJECAO_U]
set_property IOSTANDARD LVCMOS33 [get_ports INJECAO_U]

## SW11 - INJECAO_F
set_property PACKAGE_PIN R3 [get_ports INJECAO_F]
set_property IOSTANDARD LVCMOS33 [get_ports INJECAO_F]


## =====================================================================
## SAIDAS - INDICADORES
## =====================================================================

## LED0 - SAIDA_ALARME
set_property PACKAGE_PIN U16 [get_ports SAIDA_ALARME]
set_property IOSTANDARD LVCMOS33 [get_ports SAIDA_ALARME]

## LED1 - SAIDA_DEGRADACAO
set_property PACKAGE_PIN E19 [get_ports SAIDA_DEGRADACAO]
set_property IOSTANDARD LVCMOS33 [get_ports SAIDA_DEGRADACAO]

## LED2 - SAIDA_ESTADO[0]
set_property PACKAGE_PIN U19 [get_ports {SAIDA_ESTADO[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SAIDA_ESTADO[0]}]

## LED3 - SAIDA_ESTADO[1]
set_property PACKAGE_PIN V19 [get_ports {SAIDA_ESTADO[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SAIDA_ESTADO[1]}]

## LED4 - SAIDA_ESTADO[2]
set_property PACKAGE_PIN W18 [get_ports {SAIDA_ESTADO[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SAIDA_ESTADO[2]}]

## LED5 - SAIDA_MODO_TESTE
set_property PACKAGE_PIN U15 [get_ports SAIDA_MODO_TESTE]
set_property IOSTANDARD LVCMOS33 [get_ports SAIDA_MODO_TESTE]



## =====================================================================
## RESET
## =====================================================================

set_property PACKAGE_PIN U18 [get_ports RESET_BOTAO]
set_property IOSTANDARD LVCMOS33 [get_ports RESET_BOTAO]


## =====================================================================
## CONFIGURACAO DA FPGA
## =====================================================================

set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
