// Interface UART com a Basys 3 (esp_link2.vhd).
//   FPGA -> ESP: par ZONAS + CENTRAL (mesmo id) a cada mudança e a cada 500 ms, RESPOSTA,
//                STATUS/EVENTO/DIAG (só aparecem no log).
//   ESP -> FPGA: HEARTBEAT a cada 1 s e COMANDO com cmd_id de 8 bits.
// O cmd_id fica salvo na NVS: depois de um reset a ESP não repete o id do último comando,
// então o FPGA nunca confunde um comando novo com um reenvio.
// Reenvio do mesmo cmd_id é seguro: o FPGA devolve a mesma resposta sem executar de novo.
#include <Preferences.h>
#include <esp_task_wdt.h>
#include "app.h"
#include "eventos.h"
#include "fpga_proto.h"
#include "config.h"

static nucleo::GeradorEventos gerador(proximoIncidente);
static fpga::Leitor leitor;
static fpga::Montador montador;
static SemaphoreHandle_t mtxTx = nullptr;
static QueueHandle_t filaResp = nullptr;
static Preferences prefs;
static uint8_t cmdId = 0;

static void enviar(uint8_t tipo, uint8_t id, uint8_t d0, uint8_t d1, uint8_t d2) {
  uint8_t q[fpga::TAM_QUADRO];
  fpga::montar(tipo, id, d0, d1, d2, q);
  xSemaphoreTake(mtxTx, portMAX_DELAY);
  Serial2.write(q, sizeof q);
  xSemaphoreGive(mtxTx);
}

void fpgaIniciar() {
  mtxTx = xSemaphoreCreateMutex();
  filaResp = xQueueCreate(4, sizeof(fpga::Recebido));
  prefs.begin("fpga", false);
  cmdId = prefs.getUChar("cmdid", 0);
  Serial2.begin(UART_FPGA_BAUD, SERIAL_8N1, PIN_UART_RX, PIN_UART_TX);
}

bool fpgaComunicando() {
  xSemaphoreTake(g_mtx, portMAX_DELAY);
  bool ok = g.quadroValido && (millis() - g.quadroMs) < FPGA_SEM_QUADRO_MS;
  xSemaphoreGive(g_mtx);
  return ok;
}

// ---------- eventos -> JSON -> fila ----------
static void enfileirarEvento(const nucleo::Evento& e) {
  const uint32_t seq = proximoSeq();
  char id[24], inc[24], ts[32], zonas[16] = "";
  snprintf(id, sizeof id, "c1-%06u", (unsigned)seq);
  if (e.incidente) snprintf(inc, sizeof inc, "\"c1-inc-%04u\"", (unsigned)e.incidente);
  else strcpy(inc, "null");
  if (relogioOk()) {
    ts[0] = '"';
    nucleo::escreverIso8601(agoraMs(), ts + 1, sizeof ts - 2);
    strcat(ts, "\"");
  } else {
    strcpy(ts, "null");  // ponte grava o horário de chegada
  }
  if (e.tipo == nucleo::EV_DISPARO) {
    size_t p = 0;
    p += snprintf(zonas + p, sizeof zonas - p, ",\"zonas\":[");
    bool primeiro = true;
    for (int z = 0; z < 4; z++) {
      if (!(e.zonas_mask & (1 << z))) continue;
      p += snprintf(zonas + p, sizeof zonas - p, primeiro ? "%d" : ",%d", z + 1);
      primeiro = false;
    }
    snprintf(zonas + p, sizeof zonas - p, "]");
  }
  // static: so a tarefa fpga chama esta funcao, entao nao precisa ficar na pilha
  static char json[TAM_JSON_EVENTO];
  snprintf(json, sizeof json,
           "{\"event_id\":\"%s\",\"incident_id\":%s,\"seq\":%u,\"ts\":%s,\"uptime_ms\":%lu,"
           "\"zona\":%u,\"tipo\":\"%s\",\"estado\":\"%s\",\"degradado\":%s,\"motivo\":\"%s\","
           "\"teste\":%s%s}",
           id, inc, (unsigned)seq, ts, (unsigned long)millis(), (unsigned)e.zona,
           nucleo::nomeTipoEvento(e.tipo), e.estado, e.degradado ? "true" : "false", e.motivo,
           e.teste ? "true" : "false", zonas);
  filaEventoInserir(json);
  Serial.printf("[evento] %s %s z%u %s\n", id, nucleo::nomeTipoEvento(e.tipo), (unsigned)e.zona, e.motivo);
}

static void tratarQuadro(const fpga::Recebido& r) {
  if (r.tipo == fpga::T_RESPOSTA) {
    xQueueSend(filaResp, &r, 0);
    return;
  }
  nucleo::Quadro q;
  bool deg;
  if (!montador.receber(r, q, deg)) return;

  char cmd[48];
  bool mudou;
  xSemaphoreTake(g_mtx, portMAX_DELAY);
  mudou = !g.quadroValido || !nucleo::mesmoEstado(g.quadro, q) || g.modoDegradado != deg;
  g.quadro = q;
  g.quadroValido = true;
  g.quadroMs = millis();
  g.contQuadros++;
  g.modoDegradado = deg;
  memcpy(cmd, g.ultimoCmdId, sizeof cmd);
  xSemaphoreGive(g_mtx);

  // 1º quadro depois do boot vira referência (o gerador não inventa eventos).
  // static: 24 eventos de ~80 bytes estouravam a pilha da tarefa fpga no disparo
  static nucleo::Evento eventos[nucleo::MAX_EVENTOS_POR_QUADRO];
  const size_t ne = gerador.processar(q, cmd, eventos);
  for (size_t i = 0; i < ne; i++) enfileirarEvento(eventos[i]);
  if (mudou) sinalizarEstadoMudou();
}

void tarefaFpga(void*) {
  esp_task_wdt_add(nullptr);
  uint32_t ultimoHb = 0;
  uint32_t ruinsAntes = 0;

  for (;;) {
    if (g_travar == TRAVAR_FPGA) travarAgora("fpga");

    fpga::Recebido r;
    const uint32_t t0 = millis();
    while (Serial2.available() && millis() - t0 < 20) {
      if (leitor.byte((uint8_t)Serial2.read(), millis(), r)) tratarQuadro(r);
    }
    const uint32_t ruins = leitor.ruins() + montador.descartados();
    if (ruins != ruinsAntes) {
      xSemaphoreTake(g_mtx, portMAX_DELAY);
      g.quadrosRuins += ruins - ruinsAntes;
      xSemaphoreGive(g_mtx);
      ruinsAntes = ruins;
    }

    // Heartbeat: só sai se esta tarefa está rodando de verdade (o FPGA reseta a ESP sem ele).
    if (millis() - ultimoHb >= HEARTBEAT_MS) {
      ultimoHb = millis();
      enviar(fpga::T_HEARTBEAT, 0, 0, 0, 0);
    }

    esp_task_wdt_reset();
    vTaskDelay(pdMS_TO_TICKS(5));
  }
}

// Chamado pela tarefa de comandos (um de cada vez).
RespostaFpga pedirAoFpga(uint8_t acao, uint8_t zona) {
  uint8_t cmd, arg = 0;
  switch (acao) {
    case nucleo::A_ARMAR: cmd = fpga::C_ARMAR; break;
    case nucleo::A_DESARMAR: cmd = fpga::C_DESARMAR; break;
    case nucleo::A_ISOLAR: cmd = fpga::C_ISOLAR_ZONA; arg = zona; break;
    case nucleo::A_REINTEGRAR: cmd = fpga::C_REINTEGRAR_ZONA; arg = zona; break;
    default: return {false, false, fpga::M_INVALIDO};
  }
  const uint8_t id = ++cmdId;
  prefs.putUChar("cmdid", cmdId);
  xQueueReset(filaResp);

  // 2 tentativas com o mesmo id: se a resposta se perdeu, o FPGA só repete.
  for (int tentativa = 0; tentativa < 2; tentativa++) {
    enviar(fpga::T_COMANDO, id, cmd, arg, 0);
    const uint32_t t0 = millis();
    fpga::Recebido r;
    while (millis() - t0 < CMD_RESPOSTA_TIMEOUT_MS) {
      esp_task_wdt_reset();
      if (xQueueReceive(filaResp, &r, pdMS_TO_TICKS(50)) == pdTRUE && r.id == id) {
        Serial.printf("[fpga] resposta id=%u %s (%s)\n", id, r.d0 == 0 ? "ok" : "recusado",
                      fpga::textoMotivo(r.d1));
        return {true, r.d0 == 0, r.d1};
      }
    }
  }
  return {false, false, fpga::M_NENHUM};
}
