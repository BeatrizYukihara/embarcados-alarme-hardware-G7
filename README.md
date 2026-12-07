# Alarme perimétrico G7 - hardware

Parte de hardware do projeto final de Sistemas Embarcados (Mackenzie): VHDL, IPs do Vivado, integração ESP32/FPGA e maquete.
Placa: Basys 3 (xc7a35tcpg236-1), Vivado 2018.2.

A parte web (ponte MQTT, banco e painel) fica em [embarcados-alarme-web-G7](https://github.com/BeatrizYukihara/embarcados-alarme-web-G7).

## Pastas

- `bibliotecas/` - IPs próprios usados no Block Design
- `vivado/` - Block Design, XDC e script que recria o projeto
- `sim/` - testbenches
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
| bibli_zona_geral | Zona_Geral | central (MEF geral, atraso e display) |
| bibli_display_vhdl | DISP | display de 7 segmentos |
| bibli_buzzer | jingle_alarm | buzzer da sirene |

Para usar no Vivado: Settings > IP > Repository > adicionar a pasta `bibliotecas/`.

## Projeto no Vivado

No Vivado 2018.2: Tools > Run Tcl Script > `vivado/criar_projeto.tcl`.
O script cria o projeto em `build/`, aponta para `bibliotecas/`, monta o Block Design, gera o wrapper e adiciona o `pinos.xdc`. Depois é só gerar o bitstream.

- `Projeto_SE_bd.tcl` - Block Design exportado (`write_bd_tcl`)
- `Projeto_SE.bd` - Block Design original
- `Projeto_SE_wrapper.vhd` - top gerado a partir do BD
- `display_estado.vhd` - mostra d / A / U no display (desarmada, armada, disparo)
- `pinos.xdc` - pinos da Basys 3

Timing: WNS +0,533 ns depois do registrador no `Medidor_Comodo` (antes -0,085 ns).
