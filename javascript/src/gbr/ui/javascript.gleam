//// GBR: UI Javascript FFI

import gleam/option.{type Option}
import gleam/uri

/// Identificador do temporizador criado na memória para o setTimeout/setInterval.
pub type TimerID =
  String

/// Objeto de armazenamento Web Storage (`localStorage` ou `sessionStorage`).
pub type Storage

/// Efeito colateral assíncrono que encapsula uma operação sem expor `Promise`.
pub type Effect(a)

/// Gerenciador de armazenamento da API `navigator.storage`.
pub type StorageManager

/// Diretório raiz do Origin Private File System (`FileSystemDirectoryHandle`).
pub type DirectoryHandle

// --- Combinadores de efeito colateral assíncrono ----------------------------

/// Cria um `Effect` já resolvido com `value`.
@external(javascript, "../../internal/javascript_ffi.mjs", "effectResolve")
pub fn effect_resolve(value: a) -> Effect(a)

/// Transforma o valor produzido por um `Effect`.
@external(javascript, "../../internal/javascript_ffi.mjs", "effectMap")
pub fn effect_map(effect: Effect(a), fun: fn(a) -> b) -> Effect(b)

/// Encadeia outro `Effect` a partir do resultado do efeito anterior.
@external(javascript, "../../internal/javascript_ffi.mjs", "effectThen")
pub fn effect_then(effect: Effect(a), fun: fn(a) -> Effect(b)) -> Effect(b)

/// Executa o `Effect` e invoca `callback` ao concluir.
@external(javascript, "../../internal/javascript_ffi.mjs", "effectPerform")
pub fn effect_perform(effect: Effect(a), callback: fn(a) -> Nil) -> Nil

// --- Window, Navigator e Eventos ---------------------------------------------

@external(javascript, "../../internal/javascript_ffi.mjs", "windownPrint")
pub fn window_print() -> Result(Nil, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "windownIsOnline")
pub fn window_is_online() -> Result(Bool, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "windownAddEventListener")
pub fn window_add_event_listener(
  name: String,
  handler: fn(event) -> Nil,
) -> Result(Nil, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "navigatorShare")
pub fn navigator_share(
  title: String,
  message: String,
) -> Effect(Result(Nil, String))

@external(javascript, "../../internal/javascript_ffi.mjs", "navigatorCliboardWriteText")
pub fn navigator_clipboard_write_text(
  text: String,
) -> Effect(Result(Nil, String))

@external(javascript, "../../internal/javascript_ffi.mjs", "addEventListener")
pub fn add_event_listener(
  element: element,
  name: String,
  handler: fn(event) -> Nil,
) -> Nil

// --- Associações gerais e temporizadores -------------------------------------

@external(javascript, "../../internal/javascript_ffi.mjs", "getEnv")
pub fn env(key: String) -> Result(String, Nil)

@external(javascript, "../../internal/javascript_ffi.mjs", "setTimeout")
pub fn set_timeout(timer_id: TimerID, delay: Int, callback: callback) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "clearTimeout")
pub fn clear_timeout(timer_id: TimerID) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "hasTimer")
pub fn has_timer(timer_id: TimerID) -> Bool

@external(javascript, "../../internal/javascript_ffi.mjs", "locationOrigin")
pub fn location_origin() -> Result(uri.Uri, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "locationHref")
pub fn location_href() -> Result(uri.Uri, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "locationRedirectTo")
pub fn location_redirect_to(url: String) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "locationPushState")
pub fn location_push_state(url: String) -> Nil

// --- Associações de preferência de tema (darkmode) ---------------------------

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeMatchMedia")
pub fn darkmode_match_media(selector: String) -> Bool

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeAddClass")
pub fn darkmode_add_class(selector: String, class_name: String) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeRemoveClass")
pub fn darkmode_remove_class(selector: String, class_name: String) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeToggleClass")
pub fn darkmode_toggle_class(
  selector: String,
  class_name: String,
  force: Option(Bool),
) -> Bool

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeOnPrefersDark")
pub fn darkmode_on_prefers_dark(callback: fn(Bool) -> Nil) -> Nil

// --- Associações de Web Storage e StorageManager -----------------------------

@external(javascript, "../../internal/javascript_ffi.mjs", "getStorage")
pub fn get_storage() -> Result(StorageManager, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageEstimate")
pub fn storage_estimate(
  storage_manager: StorageManager,
) -> Effect(Result(#(Int, Int), String))

@external(javascript, "../../internal/javascript_ffi.mjs", "storageDirectory")
pub fn storage_directory(
  storage_manager: StorageManager,
) -> Effect(Result(DirectoryHandle, String))

@external(javascript, "../../internal/javascript_ffi.mjs", "storagePersist")
pub fn storage_persist(
  storage_manager: StorageManager,
) -> Effect(Result(Bool, String))

@external(javascript, "../../internal/javascript_ffi.mjs", "storagePersisted")
pub fn storage_persisted(
  storage_manager: StorageManager,
) -> Effect(Result(Bool, String))

@external(javascript, "../../internal/javascript_ffi.mjs", "localStorage")
pub fn local_storage() -> Result(Storage, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "sessionStorage")
pub fn session_storage() -> Result(Storage, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageLength")
pub fn storage_length(storage: Storage) -> Int

@external(javascript, "../../internal/javascript_ffi.mjs", "storageKey")
pub fn storage_key(storage: Storage, index: Int) -> Result(String, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageGetItem")
pub fn storage_get_item(storage: Storage, key: String) -> Result(String, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageSetItem")
pub fn storage_set_item(
  storage: Storage,
  key: String,
  value: String,
) -> Result(Nil, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageRemoveItem")
pub fn storage_remove_item(storage: Storage, key: String) -> Result(Nil, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageClear")
pub fn storage_clear(storage: Storage) -> Result(Nil, String)

// --- Auxiliares de download de arquivos --------------------------------------

/// Salva o conteúdo binário em um arquivo local no navegador.
@external(javascript, "../../internal/javascript_ffi.mjs", "fileDownloadSaveAs")
pub fn file_save_as(content: BitArray, filename: String) -> Result(Nil, String)

/// Salva o conteúdo binário em um arquivo local especificando o MIME type.
@external(javascript, "../../internal/javascript_ffi.mjs", "fileDownloadSaveAs")
pub fn file_save_as_mime_type(
  content: BitArray,
  filename: String,
  mime_type: String,
) -> Result(Nil, String)
