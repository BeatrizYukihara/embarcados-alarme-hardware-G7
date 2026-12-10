# montagem

## ligacoes

![ligacoes](ligacoes.png)

| sinal | pino basys 3 | obs |
|---|---|---|
| z1 pir | A14 (JB1) | |
| z1 ultrassom echo | A15 (JB7) | 5 V: divisor 1k / 2k |
| z1 ultrassom trig | G3 | |
| z2 optico | R18 | |
| z2 forca fsr402 | P17 | modulo comparador |
| z3 reed | B15 | pull-up |
| z3 capacitivo | B16 | |
| z4 vibracao | C15 | |
| z4 microfone | C16 | |
| buzzer | H1 | |
| cerca | G2 | driver isolado, 12 V |
| estrobo | A17 | driver isolado, LED 10 W / 12 V |
| esp32 tx / rx | J3 / K3 | uart 115200 (esp GPIO16/17) |
| esp32 en | L3 | reset da esp |
| rc522 | JC1-JC7 | spi |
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
3. Ligar os drivers do estrobo e da cerca na fonte de 12 V separada; o fpga so manda o sinal de 3,3 V.
4. No vivado (2018.2): `source vivado/criar_projeto.tcl`, gerar bitstream e gravar.
5. Na esp32: copiar `secrets.example.h` para `secrets.h`, preencher wi-fi e broker, gravar pela arduino ide (tirar o fio do en durante a gravacao).
6. Para tirar uma zona: desarmar, baixar a chave da zona, desligar e soltar o conector. Ao religar a zona volta pelo diagnostico.

## diagramas

- arquitetura: `arquitetura.png`
- mef da zona: `mef_zona.png`
- mef central: `mef_central.png`
