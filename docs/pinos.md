# Pinos da Basys 3

Mapa do `vivado/uart/pinos.xdc` (projeto com UART e central nova). Tudo em LVCMOS33.

## Pmods

| conector | pino FPGA | sinal | ligado em |
|---|---|---|---|
| JA1 | J1 | rc522_sck | RC522 SCK |
| JA2 | L2 | rc522_mosi | RC522 MOSI |
| JA3 | J2 | rc522_miso | RC522 MISO (pull-down) |
| JA4 | G2 | rc522_cs_n | RC522 SDA |
| JA7 | H1 | rc522_rst_n | RC522 RST |
| JA10 | G3 | buzzer | buzzer (via transistor) |
| JB2 | A16 | botao_desarme_casa | botão de desarme na casa (pull-up, aperta = GND) |
| JB3 | B15 | entrada_sensor_reed | reed (Z3) |
| JB4 | B16 | entrada_sensor_capacitivo | TTP223 (Z3) |
| JB9 | C15 | entrada_sensor_vibracao | SW-420 (Z4) |
| JB10 | C16 | entrada_sensor_microfone | KY-038 D0 (Z4) |
| JC2 | M18 | entrada_sensor_PIR | PIR (Z1) |
| JC3 | N17 | trigger_0 | HC-SR04 TRIG (Z1) |
| JC4 | P18 | entrada_echo_ultrassonico | HC-SR04 ECHO (Z1), com divisor |
| JC9 | P17 | entrada_sensor_forca | FSR402 (Z2) |
| JC10 | R18 | entrada_sensor_optico | barreira óptica (Z2) |
| XA2 | L3 | cm_estrobo | estrobo e cerca (mesmo circuito) |
| XA7 | K3 | esp_rx_pin | ESP32 GPIO17 (TX2) |
| XA8 | M3 | esp_tx_pin | ESP32 GPIO16 (RX2) |
| XA9 | M1 | esp_en_pin | ESP32 EN (reset pelo FPGA) |

Os pinos 5 e 11 de cada Pmod são GND e os pinos 6 e 12 são 3,3 V.

## Chaves e botões

| chave | pino | função |
|---|---|---|
| SW0 | V17 | injeção R (modo teste) |
| SW1, SW2 | V16, W16 | atraso: 0 / 15 / 60 / 120 s |
| SW3 a SW6 | W17, W15, V15, W14 | habilita zona 1 a 4 (0 = isolada) |
| SW7 a SW10 | W13, V2, T3, T2 | falha F da zona 1 a 4 |
| SW11 | R3 | remoto |
| SW12 | W2 | modo teste |
| SW13 | U1 | injeção U |
| SW14 | T1 | injeção F |
| SW15 | R2 | arma / desarma |
| BTNC | U18 | reset geral |
| BTNU | T18 | recalibra o ultrassom |
| BTND | U17 | reconhece degradação |
| BTNR | T17 | segurar + aproximar tag: cadastra o cartão |
| BTNL | W19 | segurar + aproximar tag: cadastra o chaveiro |

## LEDs e display

| LED | pino | sinal |
|---|---|---|
| LD0 | U16 | alarme geral |
| LD1 a LD4 | E19, U19, V19, W18 | degradação da zona 1 a 4 |
| LD5 a LD12 | U15, U14, V14, V13, V3, W3, U3, P3 | sensores: PIR, ultrassom, óptico, força, reed, capacitivo, microfone, vibração |
| LD13 | N3 | disparo |
| LD14 | P1 | dtemp |
| LD15 | L1 | stemp |

Display: segmentos W7 W6 U8 V8 U5 V5 U7, ponto V7, anodos U2 U4 V4 W4. Mostra **d** (desarmada), **A** (armada) e **U** (disparo). Pontos: 2º aceso = tag na antena, 2º piscando = esperando tag para cadastrar, 2º e 3º = tag cadastrada, último = ESP sem comunicação.
