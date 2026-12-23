//// GBR: UI Storybook Args — Decoders tipados para Storybook Controls.

import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode
import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string

/// Decodifica texto com valor padrao.
pub fn text(args: Dynamic, field: String, fallback: String) -> String {
  decode_field(args, field, fallback, decode.string)
}

/// Decodifica booleano com valor padrao.
pub fn bool(args: Dynamic, field: String, fallback: Bool) -> Bool {
  decode_field(args, field, fallback, decode.bool)
}

/// Decodifica inteiro com valor padrao.
pub fn int(args: Dynamic, field: String, fallback: Int) -> Int {
  decode_field(args, field, fallback, decode.int)
}

/// Decodifica numero de ponto flutuante com valor padrao.
pub fn float(args: Dynamic, field: String, fallback: Float) -> Float {
  decode_field(args, field, fallback, decode.float)
}

/// Decodifica texto opcional (string vazia retorna `None`).
pub fn optional_text(args: Dynamic, field: String) -> Option(String) {
  text(args, field, "")
  |> string.to_option()
}

/// Decodifica um enum textual mapeando a partir de lista `(chave, valor)`.
pub fn enum(
  args: Dynamic,
  field: String,
  fallback: a,
  mapping: List(#(String, a)),
) -> a {
  let raw = text(args, field, "")
  list.key_find(mapping, raw)
  |> result.unwrap(fallback)
}

/// Decodifica campo generico retornando `Result`.
pub fn try_field(
  args: Dynamic,
  field: String,
  decoder: decode.Decoder(a),
) -> Result(a, List(decode.DecodeError)) {
  let d = {
    use value <- decode.field(field, decoder)
    decode.success(value)
  }
  decode.run(args, d)
}

fn decode_field(
  args: Dynamic,
  field: String,
  fallback: a,
  decoder: decode.Decoder(a),
) -> a {
  let d = {
    use value <- decode.optional_field(field, fallback, decoder)
    decode.success(value)
  }
  decode.run(args, d)
  |> result.unwrap(fallback)
}
