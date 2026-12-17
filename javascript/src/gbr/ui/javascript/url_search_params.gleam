//// GBR: Wrapper Gleam para a API nativa `URLSearchParams` do JavaScript.

import gbr/js/url_search_params as gbr_usp

/// Instância opaca de `URLSearchParams` delegada para `gbr_js`.
pub type UrlSearchParams =
  gbr_usp.UrlSearchParams

/// Cria uma instância de `UrlSearchParams` a partir de uma query string.
pub fn new(query: String) -> UrlSearchParams {
  gbr_usp.new(query)
}

/// Cria uma instância de `UrlSearchParams` a partir de uma lista de pares.
pub fn from_list(entries: List(#(String, String))) -> UrlSearchParams {
  gbr_usp.from_list(entries)
}

/// Retorna a quantidade total de entradas de parâmetros de busca.
pub fn size(params: UrlSearchParams) -> Int {
  gbr_usp.size(params)
}

/// Retorna o primeiro valor associado a `key`, ou `Error(Nil)` se ausente.
pub fn get(params: UrlSearchParams, key: String) -> Result(String, Nil) {
  gbr_usp.get(params, key)
}

/// Retorna todos os valores associados a `key` na ordem de inserção.
pub fn get_all(params: UrlSearchParams, key: String) -> List(String) {
  gbr_usp.get_all(params, key)
}

/// Verifica se existe ao menos um parâmetro com o nome `key`.
pub fn has(params: UrlSearchParams, key: String) -> Bool {
  gbr_usp.has(params, key)
}

/// Verifica se existe um parâmetro `key` com o valor exato `value`.
pub fn has_value(params: UrlSearchParams, key: String, value: String) -> Bool {
  gbr_usp.has_value(params, key, value)
}

/// Retorna nova instância com o par `(key, value)` adicionado ao final.
pub fn append(
  params: UrlSearchParams,
  key: String,
  value: String,
) -> UrlSearchParams {
  gbr_usp.append(params, key, value)
}

/// Retorna nova instância definindo `value` como único valor de `key`.
pub fn set(
  params: UrlSearchParams,
  key: String,
  value: String,
) -> UrlSearchParams {
  gbr_usp.set(params, key, value)
}

/// Retorna nova instância removendo todas as ocorrências de `key`.
pub fn delete(params: UrlSearchParams, key: String) -> UrlSearchParams {
  gbr_usp.delete(params, key)
}

/// Retorna nova instância removendo apenas entradas `(key, value)`.
pub fn delete_value(
  params: UrlSearchParams,
  key: String,
  value: String,
) -> UrlSearchParams {
  gbr_usp.delete_value(params, key, value)
}

/// Retorna nova instância com os parâmetros ordenados por nome da chave.
pub fn sort(params: UrlSearchParams) -> UrlSearchParams {
  gbr_usp.sort(params)
}

/// Retorna a lista de nomes de chaves na ordem atual.
pub fn keys(params: UrlSearchParams) -> List(String) {
  gbr_usp.keys(params)
}

/// Retorna a lista de valores na ordem atual.
pub fn values(params: UrlSearchParams) -> List(String) {
  gbr_usp.values(params)
}

/// Retorna a lista de pares `#(key, value)` na ordem atual.
pub fn entries(params: UrlSearchParams) -> List(#(String, String)) {
  gbr_usp.to_list(params)
}

/// Executa `callback(key, value)` para cada entrada na ordem atual.
pub fn for_each(
  params: UrlSearchParams,
  callback: fn(String, String) -> Nil,
) -> Nil {
  gbr_usp.for_each(params, callback)
}

/// Serializa os parâmetros em uma query string sem o prefixo `?`.
pub fn to_string(params: UrlSearchParams) -> String {
  gbr_usp.to_string(params)
}
