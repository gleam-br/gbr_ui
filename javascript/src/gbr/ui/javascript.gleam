//// GBR: UI Javascript FFI (Facade compatível sobre `gbr_js`)

import gleam/javascript/promise
import gleam/option.{type Option}
import gleam/result
import gleam/uri

import gbr/js/clipboard as js_clipboard
import gbr/js/darkmode as js_darkmode
import gbr/js/env as js_env
import gbr/js/file as js_file
import gbr/js/file_system as js_fs
import gbr/js/global as js_global
import gbr/js/history as js_history
import gbr/js/location as js_location
import gbr/js/navigator as js_navigator
import gbr/js/storage as js_storage

/// Identificador do temporizador criado na memória para o setTimeout.
pub type TimerID =
  String

/// Objeto de armazenamento Web Storage (`localStorage` ou `sessionStorage`).
pub type Storage =
  js_storage.Storage

/// Efeito colateral assíncrono que encapsula uma operação sem expor `Promise`.
pub type Effect(a) =
  promise.Promise(a)

/// Gerenciador de armazenamento da API `navigator.storage`.
pub type StorageManager =
  js_storage.StorageManager

/// Diretório raiz do Origin Private File System.
pub type DirectoryHandle =
  js_fs.DirectoryHandle

// --- Combinadores de efeito colateral assíncrono ----------------------------

/// Cria um `Effect` já resolvido com `value`.
pub fn effect_resolve(value: a) -> Effect(a) {
  promise.resolve(value)
}

/// Transforma o valor produzido por um `Effect`.
pub fn effect_map(effect: Effect(a), fun: fn(a) -> b) -> Effect(b) {
  promise.map(effect, fun)
}

/// Encadeia outro `Effect` a partir do resultado do efeito anterior.
pub fn effect_then(effect: Effect(a), fun: fn(a) -> Effect(b)) -> Effect(b) {
  promise.await(effect, fun)
}

/// Executa o `Effect` e invoca `callback` ao concluir.
pub fn effect_perform(effect: Effect(a), callback: fn(a) -> Nil) -> Nil {
  let _ = promise.tap(effect, callback)
  Nil
}

// --- Window, Navigator e Eventos ---------------------------------------------

/// Imprime a página atual via `window.print()`.
pub fn window_print() -> Result(Nil, String) {
  js_global.print()
}

/// Verifica `navigator.onLine`.
pub fn window_is_online() -> Result(Bool, String) {
  js_navigator.is_online()
}

/// Registra listener de evento em `window`.
@external(javascript, "../../internal/javascript_ffi.mjs", "winListen")
pub fn window_add_event_listener(
  name: String,
  handler: fn(event) -> Nil,
) -> Result(Nil, String)

/// Compartilha texto usando Web Share API (`navigator.share`).
pub fn navigator_share(
  title: String,
  message: String,
) -> Effect(Result(Nil, String)) {
  use res <- promise.map(js_navigator.share(title, message))
  case res {
    Ok(Nil) -> Ok(Nil)
    Error(js_navigator.ShareAborted) -> Error("Share aborted by user")
    Error(js_navigator.ShareUnavailable(msg)) -> Error(msg)
    Error(js_navigator.ShareFailed(msg)) -> Error(msg)
  }
}

/// Copia texto para a área de transferência (`navigator.clipboard`).
pub fn navigator_clipboard_write_text(
  text: String,
) -> Effect(Result(Nil, String)) {
  js_clipboard.write_text(text)
}

/// Registra listener de evento diretamente em um elemento DOM.
@external(javascript, "../../internal/javascript_ffi.mjs", "addEventListener")
pub fn add_event_listener(
  element: element,
  name: String,
  handler: fn(event) -> Nil,
) -> Nil

// --- Associações gerais e temporizadores -------------------------------------

/// Lê variável de ambiente (`import.meta.env` ou `process.env`).
pub fn env(key: String) -> Result(String, Nil) {
  js_env.get(key)
}

/// Agenda timer nomeado com substituição idempotente por `timer_id`.
@external(javascript, "../../internal/javascript_ffi.mjs", "setTimeout")
pub fn set_timeout(timer_id: TimerID, delay: Int, callback: callback) -> Nil

/// Cancela timer nomeado pelo `timer_id`.
@external(javascript, "../../internal/javascript_ffi.mjs", "clearTimeout")
pub fn clear_timeout(timer_id: TimerID) -> Nil

/// Informa se existe timer ativo com `timer_id`.
@external(javascript, "../../internal/javascript_ffi.mjs", "hasTimer")
pub fn has_timer(timer_id: TimerID) -> Bool

/// Retorna `window.location.origin` parseado como `uri.Uri`.
pub fn location_origin() -> Result(uri.Uri, String) {
  use raw <- result.try(js_location.origin())
  case raw {
    "" -> Error("Empty location origin")
    _ -> uri.parse(raw) |> result.replace_error("Invalid origin URI")
  }
}

/// Retorna `window.location.href` parseado como `uri.Uri`.
pub fn location_href() -> Result(uri.Uri, String) {
  use raw <- result.try(js_location.href())
  case raw {
    "" -> Error("Empty location href")
    _ -> uri.parse(raw) |> result.replace_error("Invalid href URI")
  }
}

/// Redireciona a aba atual para `url`.
pub fn location_redirect_to(url: String) -> Nil {
  let _ = js_location.load(url)
  Nil
}

/// Atualiza a URL do histórico via `history.pushState`.
pub fn location_push_state(url: String) -> Nil {
  let _ = js_history.push(url)
  Nil
}

// --- Associações de preferência de tema (darkmode) ---------------------------

/// Avalia `window.matchMedia(selector)`.
pub fn darkmode_match_media(selector: String) -> Bool {
  js_global.match_media(selector)
}

/// Adiciona `class_name` ao elemento correspondente a `selector`.
pub fn darkmode_add_class(selector: String, class_name: String) -> Nil {
  js_darkmode.add_class(selector, class_name)
}

/// Remove `class_name` do elemento correspondente a `selector`.
pub fn darkmode_remove_class(selector: String, class_name: String) -> Nil {
  js_darkmode.remove_class(selector, class_name)
}

/// Alterna `class_name` no elemento correspondente a `selector`.
pub fn darkmode_toggle_class(
  selector: String,
  class_name: String,
  force: Option(Bool),
) -> Bool {
  js_darkmode.toggle_class(selector, class_name, force)
}

/// Escuta mudanças de `(prefers-color-scheme: dark)`.
pub fn darkmode_on_prefers_dark(callback: fn(Bool) -> Nil) -> Nil {
  let _ = js_darkmode.on_prefers_dark(callback)
  Nil
}

// --- Associações de Web Storage e StorageManager -----------------------------

/// Obtém `navigator.storage`.
pub fn get_storage() -> Result(StorageManager, String) {
  js_storage.manager()
}

/// Estima `#(quota, usage)` do `StorageManager`.
pub fn storage_estimate(
  storage_manager: StorageManager,
) -> Effect(Result(#(Int, Int), String)) {
  use res <- promise.map(js_storage.estimate(storage_manager))
  use est <- result.map(res)
  #(est.quota_bytes, est.usage_bytes)
}

/// Obtém o diretório raiz OPFS do `StorageManager`.
pub fn storage_directory(
  storage_manager: StorageManager,
) -> Effect(Result(DirectoryHandle, String)) {
  js_storage.get_directory(storage_manager)
}

/// Solicita persistência de armazenamento ao navegador.
pub fn storage_persist(
  storage_manager: StorageManager,
) -> Effect(Result(Bool, String)) {
  js_storage.persist(storage_manager)
}

/// Verifica se o armazenamento está marcado como persistente.
pub fn storage_persisted(
  storage_manager: StorageManager,
) -> Effect(Result(Bool, String)) {
  js_storage.persisted(storage_manager)
}

/// Obtém `window.localStorage`.
pub fn local_storage() -> Result(Storage, String) {
  js_storage.local()
}

/// Obtém `window.sessionStorage`.
pub fn session_storage() -> Result(Storage, String) {
  js_storage.session()
}

/// Quantidade de chaves em `storage`.
pub fn storage_length(storage: Storage) -> Int {
  js_storage.length(storage)
}

/// Chave na posição `index` de `storage`.
pub fn storage_key(storage: Storage, index: Int) -> Result(String, String) {
  js_storage.key(storage, index)
}

/// Lê valor de `key` em `storage`.
pub fn storage_get_item(
  storage: Storage,
  key: String,
) -> Result(String, String) {
  js_storage.get_item(storage, key)
}

/// Grava `value` em `key` no `storage`.
pub fn storage_set_item(
  storage: Storage,
  key: String,
  value: String,
) -> Result(Nil, String) {
  js_storage.set_item(storage, key, value)
}

/// Remove `key` de `storage`.
pub fn storage_remove_item(
  storage: Storage,
  key: String,
) -> Result(Nil, String) {
  js_storage.remove_item(storage, key)
}

/// Limpa todas as chaves de `storage`.
pub fn storage_clear(storage: Storage) -> Result(Nil, String) {
  js_storage.clear(storage)
}

// --- Auxiliares de download de arquivos --------------------------------------

/// Salva o conteúdo binário em um arquivo local no navegador.
pub fn file_save_as(
  content: BitArray,
  filename: String,
) -> Result(Nil, String) {
  js_file.download_bytes(filename, "application/octet-stream", content)
}

/// Salva o conteúdo binário em um arquivo local especificando o MIME type.
pub fn file_save_as_mime_type(
  content: BitArray,
  filename: String,
  mime_type: String,
) -> Result(Nil, String) {
  js_file.download_bytes(filename, mime_type, content)
}
