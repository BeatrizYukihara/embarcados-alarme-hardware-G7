# Alarme perimétrico G7 - hardware

Parte de hardware do projeto final de Sistemas Embarcados (Mackenzie): VHDL, IPs do Vivado, firmware da ESP32 e maquete.
Placa: Basys 3 (xc7a35tcpg236-1), Vivado 2018.2.

A parte web (ponte MQTT, banco e painel) fica em [embarcados-alarme-web-G7](https://github.com/BeatrizYukihara/embarcados-alarme-web-G7).

Vídeo: [https://youtu.be/JeXXID9FUMk](https://youtu.be/m5zOiykTWOs)

## Pastas

- `bibliotecas/` - IPs próprios usados no Block Design
- `vivado/` - Block Design, XDC e scripts do projeto
- `vivado/uart/` - central nova, link UART com a ESP32 e XDC final
- `firmware/g7_esp32/` - firmware da ESP32 (Arduino IDE)
- `sim/` - testbenches
- `docs/` - MEFs, pinos e ligações
- `maquete/` - fotos e renders da maquete em MDF 3 mm

## Bibliotecas

| pasta | IP | uso |
|---|---|---|
| bibli_sensor_pir | sensor_pir | Z1 - PIR |
| bibli_sensor_ultrassonico | Ultrassom_Top | Z1 - HC-SR04 |
| bibli_sensor_optico | sensor_barreira | Z2 - barreira óptica |
| bibli_sensor_forca | sensor_forca | Z2 - FSR402 |
| bibli_sensor_reed | sensor_magnetico | Z3 - reed |
| bibli_sensor_capacitivo | sensor_capacitivo | Z3 - TTP223 |
| bibli_sensor_vibracao | sensor_vibracao | Z4 - SW-420 |
| bibli_sensor_microfone | sensor_microfone | Z4 - KY-038 |
| bibli_MEF_zonas | MEF_zonas | MEF de cada zona |
| bibli_zona_geral | Zona_Geral | central antiga (trocada pela `central_alarme` em `vivado/uart/`) |
| bibli_display_vhdl | DISP | display de 7 segmentos |
| bibli_buzzer | jingle_alarm | buzzer da sirene |

## Projeto no Vivado

1. Tools > Run Tcl Script > `vivado/criar_projeto.tcl`: cria o projeto em `build/`, aponta para `bibliotecas/` e monta o Block Design base.
2. Tools > Run Tcl Script > `vivado/uart/integrar_uart_app.tcl`: troca a Zona_Geral pela `central_alarme`, coloca o link UART, o display e as contramedidas e usa o `vivado/uart/pinos.xdc`.
3. Generate Bitstream.

`vivado/Projeto_SE_bd.tcl` é o Block Design exportado com a central nova. Timing: WNS +0,533 ns.

## Firmware da ESP32

1. Arduino IDE com a placa **esp32 by Espressif 3.3.12** (Gerenciador de Placas) e a biblioteca **ArduinoJson**.
2. Copie `firmware/g7_esp32/secrets.example.h` para `secrets.h` na mesma pasta e preencha Wi-Fi e usuário/senha do MQTT. O `secrets.h` não vai para o git.
3. Abra `g7_esp32.ino`, escolha a placa ESP32 Dev Module e grave. Tire o fio do EN (XA2) antes de gravar.

Ligações com o FPGA e o resto da montagem: [docs/pinos.md](docs/pinos.md) e [docs/ligacoes.md](docs/ligacoes.md).

## Testes

| testbench | o que testa |
|---|---|
| `sim/tb_uart_app.vhd` | link UART: quadros, arme, desarme recusado, isolar/reintegrar |
| `sim/tb_medidor_comodo.vhd` | ultrassom corrigido x original (50 checagens) |
| `sim/tb_display_estado.vhd` | display d / A / U |
| `bibliotecas/bibli_MEF_zonas/src/TB_MEF_ZONA.vhd` | MEF de zona |
| `bibliotecas/bibli_sensor_ultrassonico/src/tb_Ultrassom.vhd` | ultrassom |
