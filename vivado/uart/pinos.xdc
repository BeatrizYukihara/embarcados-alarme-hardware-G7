
# ============================================================================
# ARQUIVO DE RESTRICOES (.xdc) - BASYS 3 REV B
# Clock, botoes, sensores, switches, LEDs e comunicacao ESP32
# ============================================================================

# ============================================================================
# CLOCK PRINCIPAL - 100 MHz
# ============================================================================
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

# ============================================================================
# BOTOES
# ============================================================================
set_property PACKAGE_PIN U18 [get_ports reset_geral]
set_property IOSTANDARD LVCMOS33 [get_ports reset_geral]

set_property PACKAGE_PIN T18 [get_ports reset_posicao_ultrassonico]
set_property IOSTANDARD LVCMOS33 [get_ports reset_posicao_ultrassonico]

# ============================================================================
# PMODS - SENSORES
# ============================================================================

# Sensor ultrassonico - ECHO
set_property PACKAGE_PIN A15 [get_ports entrada_echo_ultrassonico]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_echo_ultrassonico]

# Sensor ultrassonico - TRIGGER
set_property PACKAGE_PIN G3 [get_ports trigger_0]
set_property IOSTANDARD LVCMOS33 [get_ports trigger_0]

# Sensor de vibracao
set_property PACKAGE_PIN C15 [get_ports entrada_sensor_vibracao]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_vibracao]

# Sensor PIR
set_property PACKAGE_PIN A14 [get_ports entrada_sensor_PIR]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_PIR]

# Sensor optico - ALTERADO PARA R18
set_property PACKAGE_PIN R18 [get_ports entrada_sensor_optico]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_optico]

# Sensor de forca - ALTERADO PARA P17
set_property PACKAGE_PIN P17 [get_ports entrada_sensor_forca]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_forca]

# Sensor de microfone
set_property PACKAGE_PIN C16 [get_ports entrada_sensor_microfone]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_microfone]

# Sensor capacitivo
set_property PACKAGE_PIN B16 [get_ports entrada_sensor_capacitivo]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_capacitivo]

# Sensor reed
set_property PACKAGE_PIN B15 [get_ports entrada_sensor_reed]
set_property IOSTANDARD LVCMOS33 [get_ports entrada_sensor_reed]

# Buzzer - REALOCADO DE L3 PARA H1
set_property PACKAGE_PIN H1 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]

# ============================================================================
# SWITCHES
# ============================================================================

# Tempo da zona geral
set_property PACKAGE_PIN V16 [get_ports {tempo_zona_geral[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {tempo_zona_geral[0]}]

set_property PACKAGE_PIN W16 [get_ports {tempo_zona_geral[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {tempo_zona_geral[1]}]

# Habilitacao das zonas
set_property PACKAGE_PIN W17 [get_ports zona_1_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_1_habilitada]

set_property PACKAGE_PIN W15 [get_ports zona_2_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_2_habilitada]

set_property PACKAGE_PIN V15 [get_ports zona_3_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_3_habilitada]

set_property PACKAGE_PIN W14 [get_ports zona_4_habilitada]
set_property IOSTANDARD LVCMOS33 [get_ports zona_4_habilitada]

# Falhas das zonas
set_property PACKAGE_PIN W13 [get_ports falha_zona_1]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_1]

set_property PACKAGE_PIN V2 [get_ports falha_zona_2]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_2]

set_property PACKAGE_PIN T3 [get_ports falha_zona_3]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_3]

set_property PACKAGE_PIN T2 [get_ports falha_zona_4]
set_property IOSTANDARD LVCMOS33 [get_ports falha_zona_4]

# Sinal seg
set_property PACKAGE_PIN R2 [get_ports seg]
set_property IOSTANDARD LVCMOS33 [get_ports seg]

# Chave REMOTO
set_property PACKAGE_PIN R3 [get_ports remoto]
set_property IOSTANDARD LVCMOS33 [get_ports remoto]

# ============================================================================
# LEDS
# ============================================================================

# Alarme geral
set_property PACKAGE_PIN U16 [get_ports alarme]
set_property IOSTANDARD LVCMOS33 [get_ports alarme]

# Degradacao das zonas
set_property PACKAGE_PIN E19 [get_ports degradacao_zona_1]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_1]

set_property PACKAGE_PIN U19 [get_ports degradacao_zona_2]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_2]

set_property PACKAGE_PIN V19 [get_ports degradacao_zona_3]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_3]

set_property PACKAGE_PIN W18 [get_ports degradacao_zona_4]
set_property IOSTANDARD LVCMOS33 [get_ports degradacao_zona_4]

# Indicadores dos sensores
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

# Saidas da zona geral
set_property PACKAGE_PIN N3 [get_ports disparo]
set_property IOSTANDARD LVCMOS33 [get_ports disparo]

set_property PACKAGE_PIN P1 [get_ports dtemp]
set_property IOSTANDARD LVCMOS33 [get_ports dtemp]

set_property PACKAGE_PIN L1 [get_ports stemp]
set_property IOSTANDARD LVCMOS33 [get_ports stemp]

# ============================================================================
# UART COM ESP32 - CONECTOR JXADC
# ============================================================================

# RX - FPGA recebe dados do ESP32
set_property PACKAGE_PIN K3 [get_ports esp_rx_pin]
set_property IOSTANDARD LVCMOS33 [get_ports esp_rx_pin]

# TX - FPGA transmite dados para o ESP32
set_property PACKAGE_PIN J3 [get_ports esp_tx_pin]
set_property IOSTANDARD LVCMOS33 [get_ports esp_tx_pin]

# ENABLE
set_property PACKAGE_PIN L3 [get_ports esp_en_pin]
set_property IOSTANDARD LVCMOS33 [get_ports esp_en_pin]

# Restricao de timing UART
set_false_path -from [get_ports esp_rx_pin]

# ============================================================================
# CONFIGURACOES GERAIS
# ============================================================================
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

# ============================================================================
# BOTOES, TESTE E CONTRAMEDIDAS
# ============================================================================

# Botao de desarme da casa - JB2
set_property -dict {PACKAGE_PIN A16 IOSTANDARD LVCMOS33 PULLUP true} [get_ports botao_desarme_casa]

# Reconhecimento de degradacao - BTND
set_property -dict {PACKAGE_PIN U17 IOSTANDARD LVCMOS33} [get_ports reconhece_deg]

# Injecao do sensor R - SW0
set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports injeta_r]

# Modo teste - SW12
set_property -dict {PACKAGE_PIN W2 IOSTANDARD LVCMOS33} [get_ports modo_teste]

# Injecao do sensor U - SW13
set_property -dict {PACKAGE_PIN U1 IOSTANDARD LVCMOS33} [get_ports injeta_u]

# Injecao do sensor F - SW14
set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVCMOS33} [get_ports injeta_f]

# Contramedida cerca - G2
set_property -dict {PACKAGE_PIN G2 IOSTANDARD LVCMOS33} [get_ports cm_cerca]

# Contramedida estrobo
set_property -dict {PACKAGE_PIN A17 IOSTANDARD LVCMOS33} [get_ports cm_estrobo]

# ============================================================================
# LEITOR RFID RC522 - PMOD JC (linha de cima) e botoes de cadastro
# ============================================================================
# JC1 - SDA (chip select)
set_property -dict {PACKAGE_PIN K17 IOSTANDARD LVCMOS33} [get_ports rc522_cs_n]
# JC2 - SCK
set_property -dict {PACKAGE_PIN M18 IOSTANDARD LVCMOS33} [get_ports rc522_sck]
# JC3 - MOSI
set_property -dict {PACKAGE_PIN N17 IOSTANDARD LVCMOS33} [get_ports rc522_mosi]
# JC4 - MISO
set_property -dict {PACKAGE_PIN P18 IOSTANDARD LVCMOS33 PULLDOWN true} [get_ports rc522_miso]
# JC7 - RST
set_property -dict {PACKAGE_PIN L17 IOSTANDARD LVCMOS33} [get_ports rc522_rst_n]
# BTNR - segurar + aproximar a tag: cadastra o cartao
set_property -dict {PACKAGE_PIN T17 IOSTANDARD LVCMOS33} [get_ports btn_cad_cartao]
# BTNL - segurar + aproximar a tag: cadastra o chaveiro
set_property -dict {PACKAGE_PIN W19 IOSTANDARD LVCMOS33} [get_ports btn_cad_chaveiro]
set_false_path -from [get_ports {rc522_miso btn_cad_cartao btn_cad_chaveiro}]
# ============================================================================
# DISPLAY DE 7 SEGMENTOS
# ============================================================================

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

# ============================================================================
# RESTRICOES DE CAMINHOS ASSINCRONOS
# ============================================================================

set_false_path -from [get_ports {botao_desarme_casa reconhece_deg injeta_r modo_teste injeta_u injeta_f remoto seg}]
