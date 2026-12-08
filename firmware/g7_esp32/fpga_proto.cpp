#include "fpga_proto.h"

namespace fpga {

const char* textoMotivo(uint8_t m) {
  switch (m) {
    case M_NENHUM: return "ok";
    case M_SEM_EFEITO: return "central nao mudou no prazo";
    case M_CHAVE_LOCAL: return "chave REMOTO da placa em 0";
    case M_INVALIDO: return "comando invalido";
    case M_PROIBIDO: return "desarme remoto proibido (so pelo botao da casa)";
    case M_OCUPADO: return "FPGA ocupado com outro comando";
    case M_CENTRAL_ARMADA: return "so com a central desarmada";
    case M_CHAVE_ISOLA: return "zona isolada pela chave da placa";
    default: return "recusado pelo FPGA";
  }
}

uint8_t crc8(const uint8_t* p, size_t n) {
  uint8_t c = 0;
  for (size_t i = 0; i < n; i++) {
    c ^= p[i];
    for (int k = 0; k < 8; k++) c = (c & 0x80) ? (uint8_t)((c << 1) ^ 0x07) : (uint8_t)(c << 1);
  }
  return c;
}

void montar(uint8_t tipo, uint8_t id, uint8_t d0, uint8_t d1, uint8_t d2, uint8_t out[TAM_QUADRO]) {
  out[0] = SOF; out[1] = tipo; out[2] = id; out[3] = d0; out[4] = d1; out[5] = d2;
  out[6] = crc8(out + 1, 5);
}

bool Leitor::byte(uint8_t b, uint32_t agoraMs, Recebido& r) {
  if (pos_ != 0 && agoraMs - ultimoMs_ > 5) { pos_ = 0; ruins_++; }
  ultimoMs_ = agoraMs;
  if (pos_ == 0) {
    if (b == SOF) buf_[pos_++] = b;
    return false;
  }
  buf_[pos_++] = b;
  if (pos_ < TAM_QUADRO) return false;
  pos_ = 0;
  if (crc8(buf_ + 1, 5) != buf_[6]) { ruins_++; return false; }
  r = {buf_[1], buf_[2], buf_[3], buf_[4], buf_[5]};
  return true;
}

bool Montador::receber(const Recebido& r, nucleo::Quadro& q, bool& modoDeg) {
  if (r.tipo == T_ZONAS) {
    if (temZonas_) descartados_++;
    zonas_ = r;
    temZonas_ = true;
    return false;
  }
  if (r.tipo != T_CENTRAL) return false;
  if (!temZonas_ || zonas_.id != r.id) { temZonas_ = false; descartados_++; return false; }
  temZonas_ = false;

  nucleo::Quadro n;
  const uint8_t nib[4] = {(uint8_t)(zonas_.d0 & 0x0F), (uint8_t)(zonas_.d0 >> 4),
                          (uint8_t)(zonas_.d1 & 0x0F), (uint8_t)(zonas_.d1 >> 4)};
  for (int z = 0; z < 4; z++) {
    n.zonas[z].estado = nib[z] & 0x07;
    n.zonas[z].teste = (nib[z] & 0x08) != 0;
    n.zonas[z].falha = (zonas_.d2 >> (4 + z)) & 1;
    if (n.zonas[z].estado > nucleo::Z_AL_DEG) { descartados_++; return false; }
  }
  n.central = r.d0 >> 5;
  n.origem = (r.d0 >> 2) & 0x07;
  n.sirene = (r.d0 >> 1) & 1;
  n.atraso_s = r.d1 & 0x7F;
  if (n.central > nucleo::C_DISPARO || n.origem > nucleo::O_TEMPORIZACAO || n.atraso_s > 120) {
    descartados_++;
    return false;
  }
  q = n;
  modoDeg = r.d0 & 1;
  return true;
}

}  // namespace fpga
