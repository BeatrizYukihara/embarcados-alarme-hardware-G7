// Configuração do firmware da ESP32 (G7). Credenciais NÃO ficam aqui: veja secrets.example.h.
#pragma once

// ===================== UART com a Basys 3 =====================
// 3,3 V dos dois lados, GND comum. Resistor de 330 R em série no fio do EN.
//   GPIO16 (RX2) <- XA8 (M3) esp_tx_pin
//   GPIO17 (TX2) -> XA7 (K3) esp_rx_pin
//   EN           <- XA9 (M1) esp_en_pin  (tire este fio na hora de gravar pela IDE)
#define PIN_UART_RX       16
#define PIN_UART_TX       17
#define UART_FPGA_BAUD    115200

#define PIN_LED            2   // LED da placa: aceso = MQTT conectado, piscando = sem rede

// ===================== Políticas (fáceis de desligar) =====================
// Professor (02/12): desarme NÃO pelo app. O desarme oficial é o botão físico ligado no FPGA.
// Deixar 0. Com 1, volta a aceitar DESARMAR da nuvem (rascunho do desarme por voz).
#define PERMITIR_DESARME_REMOTO   0
// Isolar/reintegrar pelo app é extra e pode ser vetado: troque para 0 se o professor pedir.
// As chaves da Basys continuam isolando sem rede de qualquer forma.
#define PERMITIR_ISOLAR_REMOTO    1

// ===================== MQTT =====================
#define MQTT_PREFIX            "g7/central1"
#define MQTT_KEEPALIVE_S       30
#define ESTADO_PERIODO_MS      30000   // estado retido: a cada mudança e a cada 30 s
#define HEARTBEAT_MQTT_MS      30000   // "online" em conexao a cada 30 s
#define PUBACK_TIMEOUT_MS      10000   // sem PUBACK nesse prazo: reenvia o mesmo evento
#define FILA_EVENTOS           64      // eventos guardados durante queda de rede
#define TAM_JSON_EVENTO        448

// Reconexão com espera progressiva (Wi-Fi e MQTT): 1, 2, 4, ... até 60 s
#define BACKOFF_INICIAL_MS     1000
#define BACKOFF_MAX_MS         60000
#define WIFI_TENTATIVA_MS      15000   // tempo dado a cada WiFi.begin()

// ===================== Interface com o FPGA =====================
#define HEARTBEAT_MS             1000   // o FPGA reseta a ESP depois de 3 s sem quadro
#define FPGA_SEM_QUADRO_MS       3000   // sem par ZONAS+CENTRAL nesse prazo: "FPGA sem comunicação"
#define CMD_RESPOSTA_TIMEOUT_MS  2000   // por tentativa (o FPGA desiste do arme em 1,5 s)
#define CMD_ESTADO_TIMEOUT_MS    1500   // depois da resposta, espera o quadro com o estado efetivo

// ===================== Pilha das tarefas (bytes) =====================
// O disparo gera varios eventos de uma vez (JSON + gravacao na NVS): 4096 estourava a fpga.
// Confira com o comando "status" no monitor serial (linha "pilha livre").
#define PILHA_FPGA             8192
#define PILHA_CMD              8192
#define PILHA_REDE             8192

// ===================== Watchdog =====================
// Tarefas críticas inscritas no Task Watchdog (fpga, rede, comandos). Sem alimentar por esse
// tempo, a ESP reinicia (panic = true). O Interrupt Watchdog já vem ligado no core (300 ms).
#define TWDT_TIMEOUT_S         5
