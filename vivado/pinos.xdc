## ============================================================================
## ARQUIVO DE RESTRICOES (.xdc) - BASYS 3 REV B
## Clock, botoes, sensores, switches e LEDs
## ============================================================================

## ============================================================================
## CLOCK PRINCIPAL - 100 MHz
## ============================================================================
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## ============================================================================
## BOTOES
## ============================================================================
## btnC = U18
## btnU = T18

set_property PACKAGE_PIN U18 [get_ports reset_geral]
set_property IOSTANDARD LVCMOS33 [get_ports reset_geral]

set_property PACKAGE_PIN T18 [get_ports reset_posicao_ultrassonico]
set_property IOSTANDARD LVCMOS33 [get_ports reset_posicao_ultrassonico]

## ============================================================================
## PMODS
## ============================================================================


set_property PACKAGE_PIN A15 [get_ports entrada_echo_ultrassonico]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_echo_ultrassonico]

set_property PACKAGE_PIN C15 [get_ports trigger_0]
set_property IOSTANDARD LVCMOS33 [get_ports trigger_0]

set_property PACKAGE_PIN A14 [get_ports entrada_sensor_PIR]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_PIR]

set_property PACKAGE_PIN L17 [get_ports entrada_sensor_optico]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_optico]

set_property PACKAGE_PIN K17 [get_ports entrada_sensor_forca]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_forca]

set_property PACKAGE_PIN G3 [get_ports entrada_sensor_microfone]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_microfone]

set_property PACKAGE_PIN G2 [get_ports entrada_sensor_vibracao]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_vibracao]

set_property PACKAGE_PIN K3 [get_ports entrada_sensor_capacitivo]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_capacitivo]

set_property PACKAGE_PIN J3 [get_ports entrada_sensor_reed]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_reed]
# buzzer
set_property PACKAGE_PIN L3 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]

## ============================================================================
## SWITCHES
## ============================================================================

## Central - V17
set_property PACKAGE_PIN V17 [get_ports central]
set_property IOSTANDARD LVCMOS33 [get_ports central]

## Tempo da zona geral - V16 e W16
set_property PACKAGE_PIN V16 [get_ports {tempo_zona_geral[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {tempo_zona_geral[0]}]

set_property PACKAGE_PIN W16 [get_ports {tempo_zona_geral[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {tempo_zona_geral[1]}]

## Habilitacao das zonas
set_property PACKAGE_PIN W17 [get_ports zona_1_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_1_habilitada]

set_property PACKAGE_PIN W15 [get_ports zona_2_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_2_habilitada]

set_property PACKAGE_PIN V15 [get_ports zona_3_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_3_habilitada]

set_property PACKAGE_PIN W14 [get_ports zona_4_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_4_habilitada]

## Falhas das zonas
set_property PACKAGE_PIN W13 [get_ports falha_zona_1]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_1]

set_property PACKAGE_PIN V2 [get_ports falha_zona_2]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_2]

set_property PACKAGE_PIN T3 [get_ports falha_zona_3]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_3]

set_property PACKAGE_PIN T2 [get_ports falha_zona_4]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_4]

## Sinal seg
set_property PACKAGE_PIN R2 [get_ports seg]
set_property IOSTANDARD LVCMOS33 [get_ports seg]

## ============================================================================
## LEDS
## ============================================================================

## Alarme geral
set_property PACKAGE_PIN U16 [get_ports alarme]
set_property IOSTANDARD LVCMOS33 [get_ports alarme]

## Degradacao das zonas
set_property PACKAGE_PIN E19 [get_ports degradacao_zona_1]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_1]

set_property PACKAGE_PIN U19 [get_ports degradacao_zona_2]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_2]

set_property PACKAGE_PIN V19 [get_ports degradacao_zona_3]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_3]

set_property PACKAGE_PIN W18 [get_ports degradacao_zona_4]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_4]

## Indicadores dos sensores
set_property PACKAGE_PIN V14 [get_ports sensor_pir_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_pir_alarme]

set_property PACKAGE_PIN V13 [get_ports sensor_ultrassonico_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_ultrassonico_alarme]

set_property PACKAGE_PIN U14 [get_ports sensor_optico_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_optico_alarme]

set_property PACKAGE_PIN U15 [get_ports sensor_forca_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_forca_alarme]

set_property PACKAGE_PIN V3 [get_ports sensor_magnetico_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_magnetico_alarme]

set_property PACKAGE_PIN W3 [get_ports sensor_capacitivo_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_capacitivo_alarme]

set_property PACKAGE_PIN U3 [get_ports sensor_microfone_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_microfone_alarme]

set_property PACKAGE_PIN P3 [get_ports sensor_vibracao_alarme]
set_property IOSTANDARD LVCMOS33 [get_ports sensor_vibracao_alarme]

## Saidas da zona geral
set_property PACKAGE_PIN N3 [get_ports disparo]
set_property IOSTANDARD LVCMOS33 [get_ports disparo]

set_property PACKAGE_PIN P1 [get_ports dtemp]
set_property IOSTANDARD LVCMOS33 [get_ports dtemp]

set_property PACKAGE_PIN L1 [get_ports stemp]
set_property IOSTANDARD LVCMOS33 [get_ports stemp]

## ============================================================================
## CONFIGURACOES GERAIS
## ============================================================================
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
## display de 7 segmentos (colar no fim do pinos.xdc)
set_property PACKAGE_PIN W7 [get_ports {segmentos[0]}]
set_property PACKAGE_PIN W6 [get_ports {segmentos[1]}]
set_property PACKAGE_PIN U8 [get_ports {segmentos[2]}]
set_property PACKAGE_PIN V8 [get_ports {segmentos[3]}]
set_property PACKAGE_PIN U5 [get_ports {segmentos[4]}]
set_property PACKAGE_PIN V5 [get_ports {segmentos[5]}]
set_property PACKAGE_PIN U7 [get_ports {segmentos[6]}]
set_property PACKAGE_PIN V7 [get_ports ponto]
set_property PACKAGE_PIN U2 [get_ports {anodos[0]}]
set_property PACKAGE_PIN U4 [get_ports {anodos[1]}]
set_property PACKAGE_PIN V4 [get_ports {anodos[2]}]
set_property PACKAGE_PIN W4 [get_ports {anodos[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {segmentos[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports ponto]
set_property IOSTANDARD LVCMOS33 [get_ports {anodos[*]}]
