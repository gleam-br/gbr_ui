//// GBR: UI Javascript FFI

import gleam/option.{type Option}
import gleam/uri

/// Identificador do temporizador criado na memória para o setTimeout/setInterval.
pub type TimerID =
  String

/// Objeto de armazenamento Web Storage (`localStorage` ou `sessionStorage`).
pub type Storage

// --- Associações gerais e temporizadores -------------------------------------

@external(javascript, "../../internal/javascript_ffi.mjs", "getEnv")
pub fn ffi_env(key: String) -> Result(String, Nil)

@external(javascript, "../../internal/javascript_ffi.mjs", "setTimeout")
pub fn ffi_set_timeout(timer_id: TimerID, delay: Int, callback: callback) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "clearTimeout")
pub fn ffi_clear_timeout(timer_id: TimerID) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "hasTimer")
pub fn ffi_has_timer(timer_id: TimerID) -> Bool

@external(javascript, "../../internal/javascript_ffi.mjs", "locationOrigin")
pub fn ffi_do_location_origin() -> Result(uri.Uri, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "locationHref")
pub fn ffi_do_initial_uri() -> Result(uri.Uri, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "locationRedirectTo")
pub fn ffi_redirect_to(url: String) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "locationPushState")
pub fn ffi_push_state(url: String) -> Nil

// --- Associações de preferência de tema (darkmode) ---------------------------

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeMatchMedia")
pub fn ffi_match_media(selector: String) -> Bool

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeAddClass")
pub fn ffi_add_class(selector: String, class_name: String) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeRemoveClass")
pub fn ffi_remove_class(selector: String, class_name: String) -> Nil

@external(javascript, "../../internal/javascript_ffi.mjs", "darkmodeToggleClass")
pub fn ffi_toggle_class(
  selector: String,
  class_name: String,
  force: Option(Bool),
) -> Bool

// --- Associações de Web Storage (`localStorage` / `sessionStorage`) ----------

@external(javascript, "../../internal/javascript_ffi.mjs", "localStorage")
pub fn ffi_storage_local() -> Result(Storage, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "sessionStorage")
pub fn ffi_storage_session() -> Result(Storage, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageLength")
pub fn ffi_storage_length(storage: Storage) -> Int

@external(javascript, "../../internal/javascript_ffi.mjs", "storageKey")
pub fn ffi_storage_key(storage: Storage, index: Int) -> Result(String, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageGetItem")
pub fn ffi_storage_get_item(
  storage: Storage,
  key: String,
) -> Result(String, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageSetItem")
pub fn ffi_storage_set_item(
  storage: Storage,
  key: String,
  value: String,
) -> Result(Nil, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageRemoveItem")
pub fn ffi_storage_remove_item(
  storage: Storage,
  key: String,
) -> Result(Nil, String)

@external(javascript, "../../internal/javascript_ffi.mjs", "storageClear")
pub fn ffi_storage_clear(storage: Storage) -> Result(Nil, String)

// --- Auxiliares de download de arquivos --------------------------------------

/// Salva o conteúdo binário em um arquivo local no navegador.
@external(javascript, "./javascript_ffi.mjs", "fileDownloadSaveAs")
pub fn save_as(content: BitArray, filename: String) -> Result(Nil, String)

/// Salva o conteúdo binário em um arquivo local especificando o MIME type.
@external(javascript, "./javascript_ffi.mjs", "fileDownloadSaveAs")
pub fn save_as_mime_type(
  content: BitArray,
  filename: String,
  mime_type: String,
) -> Result(Nil, String)
