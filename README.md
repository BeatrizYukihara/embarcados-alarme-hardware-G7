# Alarme perimétrico G7 - hardware

Parte de hardware do projeto final de Sistemas Embarcados (Mackenzie): VHDL, IPs do Vivado, integração ESP32/FPGA e maquete.
Placa: Basys 3 (xc7a35tcpg236-1), Vivado 2018.2.

A parte web (ponte MQTT, banco e painel) fica em [embarcados-alarme-web-G7](https://github.com/BeatrizYukihara/embarcados-alarme-web-G7).

## Pastas

- `bibliotecas/` - IPs próprios usados no Block Design
- `maquete/` - fotos e renders da maquete em MDF 3 mm

## Bibliotecas

| pasta | IP | uso |
|---|---|---|
| bibli_sensor_pir | sensor_pir | Z1 - PIR |
| bibli_sensor_ultrassonico | Ultrassom_Top | Z1 - HC-SR04 |
| bibli_sensor_optico | sensor_barreira | Z2 - barreira óptica |
| bibli_sensor_forca | sensor_forca | Z2 - FSR402 |
| bibli_sensor_reed | sensor_magnetico | Z3 - reed |
| bibli_sensor_vibracao | sensor_vibracao | Z4 - SW-420 |
| bibli_sensor_microfone | sensor_microfone | Z4 - KY-038 |
| bibli_MEF_zonas | MEF_zonas | MEF de cada zona |
| bibli_zona_geral | Zona_Geral | central (MEF geral, atraso e display) |
| bibli_display_vhdl | DISP | display de 7 segmentos |

Para usar no Vivado: Settings > IP > Repository > adicionar a pasta `bibliotecas/`.
