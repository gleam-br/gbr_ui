//// GBR: UI App Route — Helpers bidirecionais puros de caminho e hash URL.

import gleam/list
import gleam/string

import lustre/attribute.{type Attribute}

/// Constroi caminho absoluto normalizado com `/` inicial a partir de segmentos.
/// Exemplo: `build_path(["pdv", "comandas"]) == "/pdv/comandas"`.
pub fn build_path(segments: List(String)) -> String {
  let clean =
    segments
    |> list.map(normalize_segment)
    |> list.filter(fn(seg) { seg != "" })

  case clean {
    [] -> "/"
    parts -> "/" <> string.join(parts, "/")
  }
}

/// Extrai segmentos limpos de um `pathname` (ex: `"/pdv/caixa/" -> ["pdv",
/// "caixa"]`).
pub fn path_segments(raw_path: String) -> List(String) {
  let without_query = case string.split_once(raw_path, "?") {
    Ok(#(path, _)) -> path
    Error(Nil) -> raw_path
  }
  without_query
  |> string.split("/")
  |> list.map(string.trim)
  |> list.filter(fn(seg) { seg != "" })
}

/// Extrai segmentos limpos de um fragmento hash (ex: `"#/pdv/bi" -> ["pdv",
/// "bi"]`).
pub fn parse_hash(raw_hash: String) -> List(String) {
  raw_hash
  |> string.trim()
  |> strip_leading_hash()
  |> path_segments()
}

/// Constroi atributo `href` normalizado para links de navegacao.
pub fn href(segments: List(String)) -> Attribute(msg) {
  attribute.href(build_path(segments))
}

// --- Internal ---------------------------------------------------------------

fn strip_leading_hash(raw: String) -> String {
  case string.starts_with(raw, "#") {
    True -> string.drop_start(raw, 1)
    False -> raw
  }
}

fn normalize_segment(segment: String) -> String {
  segment
  |> string.trim()
  |> string.replace("/", "")
  |> string.lowercase()
}
