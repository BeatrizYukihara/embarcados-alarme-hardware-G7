// Firmware da ESP32 do G7: ponte entre a central no FPGA (GPIO) e a nuvem (MQTT/TLS).
// A ESP não decide nada do alarme: só informa o que o FPGA diz e repassa pedidos
// autorizados. Se a ESP travar ou ficar sem rede, a central continua funcionando.
//
// Tarefas:
//   fpga     (prio 5, core 1) lê quadros do FPGA, gera eventos, heartbeat
//   comandos (prio 4, core 1) valida e executa comandos da nuvem
//   rede     (prio 3, core 1) Wi-Fi, NTP, MQTT, fila de eventos
//   loop()   (prio 1)         console serial de diagnóstico (não é crítica)
// As três primeiras estão inscritas no Task Watchdog.
#include <Arduino.h>
#include <esp_idf_version.h>
#include <esp_task_wdt.h>
#include "app.h"
#include "config.h"

Compartilhado g;
SemaphoreHandle_t g_mtx;
volatile uint8_t g_travar = TRAVAR_NADA;
static TaskHandle_t hFpga = nullptr, hCmd = nullptr, hRede = nullptr;

void setup() {
  fpgaIniciar();  // uart com o FPGA
  pinMode(PIN_LED, OUTPUT);
  Serial.begin(115200);
  delay(50);

  g_mtx = xSemaphoreCreateMutex();
  persistenciaIniciar();
  Serial.printf("\n[boot] G7 ESP32 | boot %u | reset: %s%s%s\n", (unsigned)contagemBoots(), motivoReset(),
                *travamentoAnterior() ? " | travamento forçado em: " : "", travamentoAnterior());

  // Task Watchdog: timeout e ação de reinício (panic = reinicia).
#if ESP_IDF_VERSION_MAJOR >= 5
  // na placa 3.x o watchdog ja vem iniciado: so reconfigura (todos os nucleos ociosos fora)
  esp_task_wdt_config_t twdt = {};
  twdt.timeout_ms = TWDT_TIMEOUT_S * 1000;
  twdt.idle_core_mask = 0;
  twdt.trigger_panic = true;
  if (esp_task_wdt_reconfigure(&twdt) != ESP_OK) esp_task_wdt_init(&twdt);
#else
  esp_task_wdt_init(TWDT_TIMEOUT_S, true);
#endif

  redeIniciar();
  xTaskCreatePinnedToCore(tarefaFpga, "fpga", PILHA_FPGA, nullptr, 5, &hFpga, 1);
  xTaskCreatePinnedToCore(tarefaComandos, "comandos", PILHA_CMD, nullptr, 4, &hCmd, 1);
  xTaskCreatePinnedToCore(tarefaRede, "rede", PILHA_REDE, nullptr, 3, &hRede, 1);
  Serial.println("[boot] tarefas iniciadas. Digite 'ajuda' no monitor serial.");
}

static void status() {
  xSemaphoreTake(g_mtx, portMAX_DELAY);
  const nucleo::Quadro q = g.quadro;
  const bool valido = g.quadroValido;
  const uint32_t idade = millis() - g.quadroMs, ruins = g.quadrosRuins, cont = g.contQuadros;
  const bool deg = g.modoDegradado;
  xSemaphoreGive(g_mtx);
  Serial.printf("MQTT %s | fila %u | relógio %s | quadros %u (ruins %u)\n", mqttConectado() ? "ok" : "off",
                (unsigned)filaEventoTamanho(), relogioOk() ? "ok" : "sem NTP", (unsigned)cont, (unsigned)ruins);
  // pilha que sobrou no pior momento desde o boot (em bytes); abaixo de ~1000 e perigoso
  Serial.printf("pilha livre: fpga %u | comandos %u | rede %u\n", (unsigned)uxTaskGetStackHighWaterMark(hFpga),
                (unsigned)uxTaskGetStackHighWaterMark(hCmd), (unsigned)uxTaskGetStackHighWaterMark(hRede));
  if (!valido) {
    Serial.println("FPGA: nenhum quadro recebido ainda");
    return;
  }
  Serial.printf("FPGA (há %u ms): central %s, sirene %d, atraso %us, MODO_DEGRADADO %d\n", (unsigned)idade,
                nucleo::nomeEstadoCentral(q.central), q.sirene, q.atraso_s, deg);
  for (int z = 0; z < 4; z++)
    Serial.printf("  Z%d %-9s teste %d falha %d\n", z + 1, nucleo::nomeEstadoZona(q.zonas[z].estado),
                  q.zonas[z].teste, q.zonas[z].falha);
}

void loop() {
  static String linha;
  while (Serial.available()) {
    const char ch = (char)Serial.read();
    if (ch != '\n' && ch != '\r') { if (linha.length() < 40) linha += ch; continue; }
    linha.trim();
    if (linha == "status") status();
    else if (linha == "travar fpga") g_travar = TRAVAR_FPGA;
    else if (linha == "travar rede") g_travar = TRAVAR_REDE;
    else if (linha == "travar cmd") g_travar = TRAVAR_CMD;
    else if (linha == "reiniciar") ESP.restart();
    else if (linha.length()) Serial.println("comandos: status | travar fpga | travar rede | travar cmd | reiniciar");
    linha = "";
  }
  delay(20);
}
