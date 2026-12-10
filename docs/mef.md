# MEFs

## Arquitetura

![Arquitetura](arquitetura.png)

A central decide sozinha. A ESP e a nuvem só pedem arme e isolamento e recebem o estado; o desarme é só local (botão da casa ou SW15).

## MEF de zona

![MEF de zona](mef_zona.png)

R e U são os dois sensores da zona e F é a falha. Em modo teste (SW12), as chaves de injeção substituem R, U e F, e a zona em teste não dispara a central.

## MEF central

![MEF central](mef_central.png)

- Atraso (SW1, SW2): 0, 15, 60 ou 120 s, só na zona 1 (porta de entrada).
- Desarme: botão da casa (JB2) ou SW15. Pedido de desarme pelo app é recusado.
- DISPARO liga buzzer, estrobo e cerca e mostra U no display.
