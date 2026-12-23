//// GBR: UI PDV Status — Semantica visual agnostica de status operacional.
////
//// Desacopla indicadores visuais de qualquer tipo de dominio do consumidor.

/// Tom semantico de um indicador de conectividade/sincronizacao.
pub type StatusTone {
  Healthy
  Busy
  Degraded
  Retrying
  Critical
}
