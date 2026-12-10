//// GBR: UI Web Framework Security

import gleam/bool
import gleam/dynamic/decode
import gleam/json
import gleam/result
import gleam/string

import gbr/ui/javascript

/// Modelo de dados genéricos de segurança do framework web.
pub opaque type Model(security) {
  Model(storage: Storage(security), data: Data(security))
}

/// Porta para persistir o token de segurança.
pub opaque type Storage(security) {
  Storage(
    load: fn() -> Result(Data(security), String),
    save: fn(Data(security)) -> Result(Nil, String),
  )
}

/// Modelo de dado genérico utilizado p/ segurança do framework web.
pub opaque type Data(security) {
  Data(security: security, refresh_timeout_millis: Int)
}

/// Codec p/ encodar e decodificar os dados persistidos.
pub opaque type Codec(security, encode) {
  Codec(encoder: fn(security) -> encode, decoder: decode.Decoder(security))
}

// --- Contrutores

/// Cria novo modelo de dados de segurança, para páginas protegidas.
/// - refresh timeout default de 30 minutos
pub fn new(storage, security) {
  let refresh_timeout_millis = default_default_refresh_timeout_millis

  Model(storage, data: Data(security:, refresh_timeout_millis:))
}

/// Carrega o modelo de dados seguro, sobre escreve o dado em `Model`.
pub fn load(model) {
  let Model(storage:, ..) = model
  use data <- result.try(storage.load())

  Model(..model, data:) |> Ok
}

/// Salva o modelo de dados seguro em `Model`.
pub fn save(model) {
  let Model(storage:, data:) = model
  use Nil <- result.try(storage.save(data))

  model |> Ok
}

///
pub fn with_security(model, security) {
  Model(..model, data: Data(..model.data, security:))
}

/// Insere novo valor refresh timeout em segundos.
pub fn with_refresh_timeout(model, refresh_timeout) {
  use <- bool.guard(refresh_timeout <= 0, model)
  let refresh_timeout_millis = refresh_timeout * 1000

  Model(..model, data: Data(..model.data, refresh_timeout_millis:))
}

/// Retorna `Data` de `Model`.
pub fn data(model) {
  let Model(data:, ..) = model
  data
}

/// Retorna de `Data`.
pub fn security(data) {
  let Data(security:, ..) = data
  security
}

/// Retorna de `Data`.
pub fn refresh_timeout(data) {
  let Data(refresh_timeout_millis:, ..) = data
  refresh_timeout_millis
}

/// Cria novo `Storage` p/ armazenar no `localStorage`.
pub fn local_storage(key, decoder codec) {
  let Codec(encoder:, decoder:) = codec
  let load = local_storage_load(key, decoder)
  let save = local_storage_save(key, encoder)

  Storage(load:, save:)
}

// -- Internal

/// Default refresh de 30 minutos.
const default_default_refresh_timeout_millis = 1_800_000

/// Salva o dado seguro no local storage.
fn local_storage_save(key, encoder) {
  fn(data) {
    let security = security(data)
    let refresh_timeout = refresh_timeout(data)
    let data = data_encode(security, refresh_timeout, encoder)
    let json = json.to_string(data)
    use storage <- result.try(javascript.local_storage())

    javascript.storage_set_item(storage, key, json)
  }
}

/// Carrega o dado seguro do local storage.
fn local_storage_load(key, decoder) {
  fn() {
    use storage <- result.try(javascript.local_storage())
    use json <- result.try(javascript.storage_get_item(storage, key))
    use data <- result.try(
      json.parse(json, data_decode(decoder))
      |> result.map_error(string.inspect),
    )

    Ok(data)
  }
}

fn data_decode(decoder) {
  use data <- decode.field("data", decoder)
  use refresh_timeout_millis <- decode.field("refresh_timeout", decode.int)
  // valida se menor ou igual a zero
  use <- bool.guard(
    refresh_timeout_millis <= 0,
    decode.failure(
      Data(
        security: Nil,
        refresh_timeout_millis: default_default_refresh_timeout_millis,
      ),
      "refresh_timeout",
    ),
  )

  Data(security: data, refresh_timeout_millis:) |> decode.success
}

fn data_encode(security, refresh_timeout, encoder) {
  let data = security |> encoder
  let refresh_timeout = refresh_timeout |> json.int

  [
    #("data", data),
    #("refresh_timeout", refresh_timeout),
  ]
  |> json.object
}
