# montagem

## ligacoes

![ligacoes](ligacoes.png)

| sinal | pino basys 3 | obs |
|---|---|---|
| z1 pir | M18 (JC2) | |
| z1 ultrassom echo | P18 (JC4) | 5 V: divisor 1k / 2k |
| z1 ultrassom trig | N17 (JC3) | |
| z2 optico | R18 | |
| z2 forca fsr402 | P17 | modulo comparador |
| z3 reed | B15 | pull-up |
| z3 capacitivo | B16 | |
| z4 vibracao | C15 | |
| z4 microfone | C16 | |
| buzzer | G3 (JA10) | |
| estrobo + cerca | L3 (XA2) | mesmo sinal, driver isolado, 12 V |
| esp32 tx / rx | M3 / K3 | uart 115200 (esp GPIO16/17) |
| esp32 en | M1 (XA9) | reset da esp |
| rc522 | JA1-JA4, JA7 | spi, 3,3 V |
| botao da casa | A16 (JB2) | pull-up |

Referencia: `vivado/uart/pinos.xdc`.

## chaves e botoes

| controle | funcao |
|---|---|
| SW15 | arma / desarma |
| SW1-SW2 | atraso da z1: 0, 15, 60, 120 s |
| SW3-SW6 | habilita z1-z4 (0 = isolada) |
| SW12 | modo teste |
| SW0 / SW13 / SW14 | injeta R / U / F |
| BTND | reconhece degradacao |
| BTNR / BTNL | cadastra cartao / chaveiro (segurar + aproximar) |
| botao da casa | desarme |

## passos

1. Encaixar os comodos z1-z4 e ligar o cabo de cada zona nos pinos da tabela.
2. Ligar a esp32 (tx, rx, en e gnd comum) e o rc522.
3. Ligar o driver do estrobo e da cerca (mesmo sinal, L3) na fonte de 12 V separada; o fpga so manda o sinal de 3,3 V.
4. No vivado (2018.2): `source vivado/criar_projeto.tcl`, gerar bitstream e gravar.
5. Na esp32: copiar `secrets.example.h` para `secrets.h`, preencher wi-fi e broker, gravar pela arduino ide (tirar o fio do en durante a gravacao).
6. Para tirar uma zona: desarmar, baixar a chave da zona, desligar e soltar o conector. Ao religar a zona volta pelo diagnostico.

## diagramas

- arquitetura: `arquitetura.png`
- mef da zona: `mef_zona.png`
- mef central: `mef_central.png`
