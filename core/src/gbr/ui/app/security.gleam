//// GBR: UI Web Framework Security

import gleam/bool
import gleam/dynamic
import gleam/dynamic/decode
import gleam/json
import gleam/result
import gleam/string

import gbr/ui/app/storage

/// Modelo de dados genéricos de segurança do framework web.
pub opaque type Model(security) {
  Model(security: security, refresh_timeout_millis: Int)
}

/// Codec p/ encodar e decodificar os dados persistidos.
pub opaque type Codec(security, encode) {
  Codec(encoder: fn(security) -> encode, decoder: decode.Decoder(security))
}

/// Cria novo modelo de dados de segurança, para páginas protegidas.
/// - refresh timeout default de 30 minutos
pub fn new(security, refresh_timeout_millis) {
  Model(security:, refresh_timeout_millis:)
}

///
pub fn with_security(model, security) {
  Model(..model, security:)
}

/// Insere novo valor refresh timeout em segundos.
pub fn with_refresh_timeout(model, refresh_timeout) {
  use <- bool.guard(refresh_timeout <= 0, model)
  let refresh_timeout_millis = refresh_timeout * 1000

  with_refresh_timeout_millis(model, refresh_timeout_millis)
}

/// Insere novo valor refresh timeout em milesegundos.
pub fn with_refresh_timeout_millis(model, refresh_timeout_millis) {
  Model(..model, refresh_timeout_millis:)
}

/// Retorna de `Data`.
pub fn security(model) {
  let Model(security:, ..) = model
  security
}

/// Retorna de `Data`.
pub fn refresh_timeout(model) {
  let Model(refresh_timeout_millis:, ..) = model
  refresh_timeout_millis
}
