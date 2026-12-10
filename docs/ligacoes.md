# Ligações e potência

## Regras

- Os pinos da Basys 3 são de 3,3 V e não aguentam 5 V.
- Os sensores alimentados em 5 V que devolvem 5 V passam por divisor ou conversor de nível antes do FPGA.
- Carga nenhuma sai direto do pino: o pino só comanda um transistor, MOSFET ou optoacoplador.
- O GND da Basys, da ESP32 e dos sensores é comum. A fonte de 12 V das contramedidas fica separada, e só o GND do driver se junta.
- Cabos de sinal e de potência correm separados na central de cabos.

## Sensores

| sensor | alimentação | saída | adaptação |
|---|---|---|---|
| HC-SR04 | 5 V | ECHO 5 V | divisor 1 kΩ / 2 kΩ no ECHO; TRIG direto (3,3 V basta) |
| PIR | 5 V | 3,3 V | direto |
| barreira óptica | 3,3 V | digital | direto |
| FSR402 | 3,3 V | divisor com resistor de 10 kΩ | direto |
| reed | - | contato | pull-up para 3,3 V |
| TTP223 | 3,3 V | digital | direto |
| SW-420 | 3,3 V | D0 | direto |
| KY-038 | 3,3 V | D0 | direto |

## ESP32

- UART 115200 no JXADC: FPGA XA1 (J3) → GPIO16, GPIO17 → FPGA XA7 (K3). As duas placas são 3,3 V, então a ligação é direta.
- EN da ESP32 no XA2 (L3), com resistor de 330 Ω em série: o FPGA reseta a ESP depois de 3 s sem quadro.
- Para gravar a ESP pelo USB, tire o fio do EN.

## Contramedidas

| saída | pino | driver | carga |
|---|---|---|---|
| buzzer | JA7 (H1) | transistor NPN (ex.: BC337) + resistor de base 1 kΩ | buzzer 5 V |
| estrobo | JB8 (A17) | habilita o 555; saída do 555 no gate de um MOSFET logic-level (ex.: IRLZ44N) | LED 10 W / 12 V |
| cerca | JA4 (G2) | optoacoplador (ex.: PC817) + relé | módulo da cerca, isolado do FPGA |

A cerca só é ligada em alta tensão com o professor presente. Na bancada, a saída aciona só o relé ou um LED.
