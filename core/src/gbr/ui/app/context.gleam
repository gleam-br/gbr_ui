//// GBR: UI App Framework Context inicial.

import gleam/option.{type Option, None, Some}

import gbr/ui/app/darkmode
import gbr/ui/app/logger
import gbr/ui/app/security

/// Modelo de dados do contexto do app.
pub opaque type Model(security) {
  Model(
    mode: Mode,
    logger: logger.Model,
    darkmode: Option(darkmode.Model),
    security: Option(security.Model(security)),
  )
}

/// Modo de execução do app.
pub type Mode {
  Testing
  Production
  Development
  Custom(String)
}

/// Cria novo app, utilizando logger.
/// - mode: development
pub fn new(mode, logger) {
  Model(mode:, logger:, security: None, darkmode: None)
}

/// Cria novo app padrão (default):
/// - mode: default development
/// - logger: debug em console.log
pub fn default() {
  logger.default(logger.Debug) |> new(Development, _)
}

/// Altera o modo de execução da app.
pub fn with_mode(model, mode) {
  Model(..model, mode:)
}

/// Altera o logger da app.
pub fn with_logger(model, logger) {
  Model(..model, logger:)
}

/// Define a configuracao de darkmode do contexto.
pub fn with_darkmode(model, dm) {
  Model(..model, darkmode: Some(dm))
}

/// Retorna a configuracao de darkmode do contexto.
pub fn darkmode(model) -> Option(darkmode.Model) {
  let Model(darkmode:, ..) = model
  darkmode
}
