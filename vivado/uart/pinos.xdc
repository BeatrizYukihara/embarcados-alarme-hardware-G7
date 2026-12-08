
## ============================================================================
## ARQUIVO DE RESTRICOES (.xdc) - BASYS 3 REV B
## Clock, botoes, sensores, switches, LEDs e comunicacao ESP32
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
## PMODS - SENSORES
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

## Buzzer
set_property PACKAGE_PIN L3 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]

## ============================================================================
## SWITCHES
## ============================================================================

## Central - V17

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

## Chave REMOTO - SW11
## 1 = ESP pode armar/desarmar
## 0 = somente controles locais
set_property PACKAGE_PIN R3 [get_ports remoto]
set_property IOSTANDARD LVCMOS33 [get_ports remoto]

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
## UART COM ESP32 - PMOD JA
## ============================================================================

set_property PACKAGE_PIN J1 [get_ports esp_tx_pin]    ;# JA1 -> GPIO16 (RX2) ESP32
set_property PACKAGE_PIN L2 [get_ports esp_rx_pin]    ;# JA2 <- GPIO17 (TX2) ESP32
set_property PACKAGE_PIN J2 [get_ports esp_en_pin]    ;# JA3 -> EN ESP32 (resistor serie 330 ohm)

set_property IOSTANDARD LVCMOS33 [get_ports {esp_tx_pin esp_rx_pin esp_en_pin}]

## ============================================================================
## RESTRICAO DE TIMING UART
## ============================================================================

set_false_path -from [get_ports esp_rx_pin]

## ============================================================================
## CONFIGURACOES GERAIS
## ============================================================================

set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

## ---- central nova, botoes, teste e contramedidas (integrar_uart_app.tcl) ----
## SW0 (V17) deixou de ser a chave central e virou injecao do sensor R no modo teste
## BTNR e BTNL ficam livres para o cartao e o chaveiro
set_property -dict {PACKAGE_PIN A16 IOSTANDARD LVCMOS33 PULLUP true} [get_ports botao_desarme_casa] ;# JB2, botao da casa ao GND
set_property -dict {PACKAGE_PIN U17 IOSTANDARD LVCMOS33} [get_ports reconhece_deg]              ;# BTND
set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports injeta_r]                   ;# SW0
set_property -dict {PACKAGE_PIN W2  IOSTANDARD LVCMOS33} [get_ports modo_teste]                 ;# SW12
set_property -dict {PACKAGE_PIN U1  IOSTANDARD LVCMOS33} [get_ports injeta_u]                   ;# SW13
set_property -dict {PACKAGE_PIN T1  IOSTANDARD LVCMOS33} [get_ports injeta_f]                   ;# SW14
set_property -dict {PACKAGE_PIN B16 IOSTANDARD LVCMOS33} [get_ports cm_cerca]                   ;# JB4
set_property -dict {PACKAGE_PIN A17 IOSTANDARD LVCMOS33} [get_ports cm_estrobo]                 ;# JB8
set_property -dict {PACKAGE_PIN W7 IOSTANDARD LVCMOS33} [get_ports {display_seg[0]}]
set_property -dict {PACKAGE_PIN W6 IOSTANDARD LVCMOS33} [get_ports {display_seg[1]}]
set_property -dict {PACKAGE_PIN U8 IOSTANDARD LVCMOS33} [get_ports {display_seg[2]}]
set_property -dict {PACKAGE_PIN V8 IOSTANDARD LVCMOS33} [get_ports {display_seg[3]}]
set_property -dict {PACKAGE_PIN U5 IOSTANDARD LVCMOS33} [get_ports {display_seg[4]}]
set_property -dict {PACKAGE_PIN V5 IOSTANDARD LVCMOS33} [get_ports {display_seg[5]}]
set_property -dict {PACKAGE_PIN U7 IOSTANDARD LVCMOS33} [get_ports {display_seg[6]}]
set_property -dict {PACKAGE_PIN V7 IOSTANDARD LVCMOS33} [get_ports display_dp]
set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {display_an[0]}]
set_property -dict {PACKAGE_PIN U4 IOSTANDARD LVCMOS33} [get_ports {display_an[1]}]
set_property -dict {PACKAGE_PIN V4 IOSTANDARD LVCMOS33} [get_ports {display_an[2]}]
set_property -dict {PACKAGE_PIN W4 IOSTANDARD LVCMOS33} [get_ports {display_an[3]}]
set_false_path -from [get_ports {botao_desarme_casa reconhece_deg injeta_r modo_teste injeta_u injeta_f remoto seg}]
