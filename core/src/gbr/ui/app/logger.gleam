//// Despacho estruturado de logs da aplicação administrativa.

import gleam/bool
import gleam/io
import gleam/option.{type Option, None, Some}
import gleam/string

/// Modelo de configuração do logger administrativo.
pub type Model {
  Model(
    level: Level,
    disabled: Bool,
    prefix: Option(String),
    println: fn(String, Level) -> Nil,
  )
}

/// Níveis de severidade suportados pelo logger.
pub type Level {
  Debug
  Info
  Warn
  Error
}

/// Cria novo logger default, usando `console.log*`.
pub fn default(level) {
  use message, level <- new(level)

  case level {
    Error -> io.println_error("ERROR " <> message)
    level -> [string.inspect(level), message] |> string.join(" ") |> io.println
  }
}

/// Cria um novo logger habilitado no nível informado.
pub fn new(level: Level, println) -> Model {
  Model(level:, println:, disabled: False, prefix: None)
}

/// Variante CPS (`use`) de `new`.
pub fn use_new(level: Level, println, callback) -> result {
  new(level, println) |> callback
}

/// Constrói um logger a partir do nome textual do nível (fallback `Info`).
pub fn from_string(level_text: String, println) -> Model {
  let parsed_level = case string.lowercase(string.trim(level_text)) {
    "debug" -> Debug
    "info" -> Info
    "warn" | "warning" -> Warn
    "error" -> Error
    _ -> Info
  }

  new(parsed_level, println)
}

/// Atualiza o prefixo usado em todos os logs.
pub fn with_prefix(model, prefix) {
  Model(..model, prefix: Some(prefix))
}

/// Atualiza o nível de severidade do logger.
pub fn with_level(model: Model, level: Level) -> Model {
  Model(..model, level:)
}

/// Retorna o nível de severidade configurado no logger.
pub fn level(model: Model) -> Level {
  let Model(level:, ..) = model
  level
}

/// Variante CPS (`use`) de `set_level`.
pub fn use_level(
  model: Model,
  level: Level,
  callback: fn(Model) -> result,
) -> result {
  with_level(model, level) |> callback
}

/// Recupera se o logger está desabilitado.
pub fn disabled(model) {
  let Model(disabled:, ..) = model
  disabled
}

/// Habilita ou desabilita a emissão de logs no console.
pub fn with_disabled(model: Model, disabled: Bool) -> Model {
  Model(..model, disabled:)
}

/// Variante CPS (`use`) de `set_disabled`.
pub fn use_disabled(
  model: Model,
  disabled: Bool,
  callback: fn(Model) -> result,
) -> result {
  with_disabled(model, disabled) |> callback
}

/// Emite uma mensagem de nível `Debug`.
pub fn debug(model: Model, message: String) -> Nil {
  log(model, Debug, message)
}

/// Emite uma mensagem de nível `Info`.
pub fn info(model: Model, message: String) -> Nil {
  log(model, Info, message)
}

/// Emite uma mensagem de nível `Warn`.
pub fn warn(model: Model, message: String) -> Nil {
  log(model, Warn, message)
}

/// Emite uma mensagem de nível `Error`.
pub fn error(model: Model, message: String) -> Nil {
  log(model, Error, message)
}

/// Log level is enabled by logger config.
pub fn is_enabled(model, level_at) {
  let Model(level:, ..) = model

  case level, level_at {
    Info, Debug -> False
    Warn, Debug | Warn, Info -> False
    Error, Debug | Error, Info | Error, Warn -> False
    Debug, _ | Info, _ | Warn, _ | Error, _ -> True
  }
}

/// Emite uma mensagem no nível explicitamente informado.
pub fn log(model: Model, level: Level, message: String) -> Nil {
  let Model(prefix:, disabled:, println:, ..) = model

  use <- bool.guard(disabled, Nil)
  use <- bool.guard(is_enabled(model, level), Nil)

  prefix
  |> option.map(fn(prefix) { [prefix, message] |> string.join(" ") })
  |> option.unwrap(message)
  |> println(level)
}
