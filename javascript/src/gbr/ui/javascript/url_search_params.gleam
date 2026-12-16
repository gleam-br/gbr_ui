//// GBR: Wrapper Gleam para a API nativa `URLSearchParams` do JavaScript.

/// Instância opaca de `URLSearchParams` manipulada via FFI.
pub type UrlSearchParams

/// Cria uma instância de `UrlSearchParams` a partir de uma query string.
@external(javascript, "../../../internal/javascript_ffi.mjs", "newUrlSearchParams")
pub fn new(query: String) -> UrlSearchParams

/// Cria uma instância de `UrlSearchParams` a partir de uma lista de pares.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsFromList")
pub fn from_list(entries: List(#(String, String))) -> UrlSearchParams

/// Retorna a quantidade total de entradas de parâmetros de busca.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsSize")
pub fn size(params: UrlSearchParams) -> Int

/// Retorna o primeiro valor associado a `key`, ou `Error(Nil)` se ausente.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsInstanceGet")
pub fn get(params: UrlSearchParams, key: String) -> Result(String, Nil)

/// Retorna todos os valores associados a `key` na ordem de inserção.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsGetAll")
pub fn get_all(params: UrlSearchParams, key: String) -> List(String)

/// Verifica se existe ao menos um parâmetro com o nome `key`.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsHas")
pub fn has(params: UrlSearchParams, key: String) -> Bool

/// Verifica se existe um parâmetro `key` com o valor exato `value`.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsHasValue")
pub fn has_value(params: UrlSearchParams, key: String, value: String) -> Bool

/// Retorna nova instância com o par `(key, value)` adicionado ao final.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsAppend")
pub fn append(
  params: UrlSearchParams,
  key: String,
  value: String,
) -> UrlSearchParams

/// Retorna nova instância definindo `value` como único valor de `key`.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsSet")
pub fn set(
  params: UrlSearchParams,
  key: String,
  value: String,
) -> UrlSearchParams

/// Retorna nova instância removendo todas as ocorrências de `key`.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsDelete")
pub fn delete(params: UrlSearchParams, key: String) -> UrlSearchParams

/// Retorna nova instância removendo apenas entradas `(key, value)`.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsDeleteValue")
pub fn delete_value(
  params: UrlSearchParams,
  key: String,
  value: String,
) -> UrlSearchParams

/// Retorna nova instância com os parâmetros ordenados por nome da chave.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsSort")
pub fn sort(params: UrlSearchParams) -> UrlSearchParams

/// Retorna a lista de nomes de chaves na ordem atual.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsKeys")
pub fn keys(params: UrlSearchParams) -> List(String)

/// Retorna a lista de valores na ordem atual.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsValues")
pub fn values(params: UrlSearchParams) -> List(String)

/// Retorna a lista de pares `#(key, value)` na ordem atual.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsEntries")
pub fn entries(params: UrlSearchParams) -> List(#(String, String))

/// Executa `callback(key, value)` para cada entrada na ordem atual.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsForEach")
pub fn for_each(
  params: UrlSearchParams,
  callback: fn(String, String) -> Nil,
) -> Nil

/// Serializa os parâmetros em uma query string sem o prefixo `?`.
@external(javascript, "../../../internal/javascript_ffi.mjs", "urlSearchParamsToString")
pub fn to_string(params: UrlSearchParams) -> String
