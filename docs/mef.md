# MEFs

## Arquitetura

```mermaid
flowchart LR
  S[8 sensores] --> Z[4 MEFs de zona]
  Z -- AL_Z / DEG_Z --> C[MEF central]
  C --> D[display d/A/U]
  C --> B[buzzer, estrobo, cerca]
  C <-- UART --> E[ESP32]
  E <-- MQTT/TLS --> N[EMQX] --> P[ponte] --> DB[(Supabase)]
  DB --> W[painel]
  BT[botão da casa / SW15] --> C
```

A central decide sozinha. A ESP e a nuvem só pedem arme e isolamento e recebem o estado; o desarme é só local (botão da casa ou SW15).

## MEF de zona

![MEF de zona](mef_zona.png)

```mermaid
stateDiagram-v2
  [*] --> ISOLADA
  ISOLADA --> MONITORA: EN = 1
  MONITORA --> VIGIA: central armada
  VIGIA --> CONFIRMA: RU = 01 ou 10 (AL = 1)
  CONFIRMA --> AL_NORMAL: RU = 11 dentro de Tcorr
  CONFIRMA --> AL_DEG: Tcorr expirou
  VIGIA --> AL_DEG: F = 1
  AL_NORMAL --> MONITORA: desarme
  AL_DEG --> MONITORA: desarme + reconhece DEG
  MONITORA --> ISOLADA: EN = 0
```

R e U são os dois sensores da zona e F é a falha. Em modo teste (SW12), as chaves de injeção substituem R, U e F, e a zona em teste não dispara a central.

## MEF central

```mermaid
stateDiagram-v2
  [*] --> DESARMADA
  DESARMADA --> ARMANDO: SW15 ou pedido do app
  ARMANDO --> ARMADA: tempo de saída
  ARMADA --> ATRASO: AL na zona 1 com atraso > 0
  ARMADA --> DISPARO: AL em outra zona ou atraso = 0
  ATRASO --> DISPARO: atraso esgotou ou AL em outra zona
  ARMANDO --> DESARMADA: desarme
  ARMADA --> DESARMADA: desarme
  ATRASO --> DESARMADA: desarme
  DISPARO --> DESARMADA: desarme
```

- Atraso (SW1, SW2): 0, 15, 60 ou 120 s, só na zona 1 (porta de entrada).
- Desarme: botão da casa (JB2) ou SW15. Pedido de desarme pelo app é recusado.
- DISPARO liga buzzer, estrobo e cerca e mostra U no display.
