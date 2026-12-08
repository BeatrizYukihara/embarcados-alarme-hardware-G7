// Protocolo UART com o FPGA (esp_link2.vhd). Código puro, testado no PC (teste_host/).
// Quadro: AA | tipo | id | d0 | d1 | d2 | crc8 (polinômio 0x07 sobre tipo..d2), 115200 8N1.
#pragma once
#include <stdint.h>
#include <stddef.h>
#include "quadro.h"

namespace fpga {

constexpr uint8_t SOF = 0xAA;
constexpr size_t TAM_QUADRO = 7;

enum Tipo : uint8_t {
  T_COMANDO = 0x01, T_HEARTBEAT = 0x02,
  T_STATUS = 0x10, T_EVENTO = 0x11, T_RESPOSTA = 0x12, T_DIAG = 0x13,
  T_ZONAS = 0x14, T_CENTRAL = 0x15,
};

enum Cmd : uint8_t {
  C_ARMAR = 1, C_DESARMAR = 2, C_ISOLAR_MASCARA = 3, C_PEDIR_ESTADO = 4,
  C_ISOLAR_ZONA = 5, C_REINTEGRAR_ZONA = 6,
};

// motivo da RESPOSTA (d1)
enum Motivo : uint8_t {
  M_NENHUM = 0, M_SEM_EFEITO, M_CHAVE_LOCAL, M_INVALIDO, M_PROIBIDO, M_OCUPADO,
  M_CENTRAL_ARMADA, M_CHAVE_ISOLA,
};
const char* textoMotivo(uint8_t m);

uint8_t crc8(const uint8_t* p, size_t n);
void montar(uint8_t tipo, uint8_t id, uint8_t d0, uint8_t d1, uint8_t d2, uint8_t out[TAM_QUADRO]);

struct Recebido {
  uint8_t tipo, id, d0, d1, d2;
};

// Junta bytes em quadros. Descarta quadro com CRC errado ou parado no meio (> 5 ms sem byte).
class Leitor {
 public:
  // retorna true quando `r` tem um quadro válido
  bool byte(uint8_t b, uint32_t agoraMs, Recebido& r);
  uint32_t ruins() const { return ruins_; }

 private:
  uint8_t buf_[TAM_QUADRO];
  size_t pos_ = 0;
  uint32_t ultimoMs_ = 0;
  uint32_t ruins_ = 0;
};

// Junta o par ZONAS + CENTRAL (mesmo id) num Quadro do firmware.
class Montador {
 public:
  // retorna true quando o par fechou e `q`/`modoDeg` estão prontos
  bool receber(const Recebido& r, nucleo::Quadro& q, bool& modoDeg);
  uint32_t descartados() const { return descartados_; }

 private:
  bool temZonas_ = false;
  Recebido zonas_{};
  uint32_t descartados_ = 0;
};

}  // namespace fpga
