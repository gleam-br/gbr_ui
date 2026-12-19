//// GBR: UI App Field — Campo de formulario tipado com parse imediato.
////
//// Gleam puro, reutilizavel em qualquer app Lustre (PDV, Admin, ERP, Blog).

import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/string

/// Erro canonico de validacao de um campo digitado.
pub type FieldError {
  Empty
  InvalidFormat
  OutOfRange
  Custom(String)
}

/// Campo opaco que preserva o texto bruto, resultado validado e estado
/// `touched`.
pub opaque type Field(a) {
  Field(raw: String, parsed: Result(a, FieldError), touched: Bool)
}

/// Cria um campo vazio nao tocado, ja validado pelo parser fornecido.
pub fn new(parse: fn(String) -> Result(a, FieldError)) -> Field(a) {
  Field(raw: "", parsed: parse(""), touched: False)
}

/// Cria um campo pre-preenchido (nao tocado) validado pelo parser.
pub fn from_raw(
  raw: String,
  parse: fn(String) -> Result(a, FieldError),
) -> Field(a) {
  Field(raw:, parsed: parse(raw), touched: False)
}

/// Atualiza o texto bruto digitado, marca `touched = True` e recalcula o
/// valor tipado.
pub fn input(
  _field: Field(a),
  raw: String,
  parse: fn(String) -> Result(a, FieldError),
) -> Field(a) {
  Field(raw:, parsed: parse(raw), touched: True)
}

/// Retorna o texto bruto digitado pelo usuario.
pub fn raw(field: Field(a)) -> String {
  field.raw
}

/// Retorna o valor validado ou o erro do campo.
pub fn value(field: Field(a)) -> Result(a, FieldError) {
  field.parsed
}

/// Informa se o usuario ja interagiu com o campo.
pub fn touched(field: Field(a)) -> Bool {
  field.touched
}

/// Indica se o texto bruto esta vazio apos `string.trim`.
pub fn is_empty(field: Field(a)) -> Bool {
  string.trim(field.raw) == ""
}

/// Retorna o erro de validacao, independente de `touched`.
pub fn error(field: Field(a)) -> Option(FieldError) {
  case field.parsed {
    Ok(_) -> None
    Error(err) -> Some(err)
  }
}

/// Retorna o erro apenas quando o campo ja foi tocado ou nao esta vazio.
pub fn visible_error(field: Field(a)) -> Option(FieldError) {
  case field.touched || !is_empty(field) {
    True -> error(field)
    False -> None
  }
}

// --- Parsers Genericos Reutilizaveis ----------------------------------------

/// Valida texto nao vazio apos `string.trim`.
pub fn non_empty(raw: String) -> Result(String, FieldError) {
  let trimmed = string.trim(raw)
  case trimmed == "" {
    True -> Error(Empty)
    False -> Ok(trimmed)
  }
}

/// Valida inteiro estritamente positivo (`> 0`).
pub fn positive_int(raw: String) -> Result(Int, FieldError) {
  let trimmed = string.trim(raw)
  case trimmed == "" {
    True -> Error(Empty)
    False ->
      case int.parse(trimmed) {
        Error(Nil) -> Error(InvalidFormat)
        Ok(n) if n > 0 -> Ok(n)
        Ok(_) -> Error(OutOfRange)
      }
  }
}

/// Valida inteiro nao negativo (`>= 0`).
pub fn non_negative_int(raw: String) -> Result(Int, FieldError) {
  let trimmed = string.trim(raw)
  case trimmed == "" {
    True -> Error(Empty)
    False ->
      case int.parse(trimmed) {
        Error(Nil) -> Error(InvalidFormat)
        Ok(n) if n >= 0 -> Ok(n)
        Ok(_) -> Error(OutOfRange)
      }
  }
}

/// Valida inteiro dentro do intervalo inclusivo `[min, max]`.
pub fn int_in_range(
  raw: String,
  min: Int,
  max: Int,
) -> Result(Int, FieldError) {
  let trimmed = string.trim(raw)
  case trimmed == "" {
    True -> Error(Empty)
    False ->
      case int.parse(trimmed) {
        Error(Nil) -> Error(InvalidFormat)
        Ok(n) if n >= min && n <= max -> Ok(n)
        Ok(_) -> Error(OutOfRange)
      }
  }
}

/// Valida comprimento minimo de texto apos `string.trim`.
pub fn min_length(min: Int) -> fn(String) -> Result(String, FieldError) {
  fn(raw: String) {
    let trimmed = string.trim(raw)
    case trimmed == "" {
      True -> Error(Empty)
      False ->
        case string.length(trimmed) >= min {
          True -> Ok(trimmed)
          False -> Error(OutOfRange)
        }
    }
  }
}

/// Valida formato basico de e-mail (`local@dominio.tld`).
pub fn email(raw: String) -> Result(String, FieldError) {
  let trimmed = string.trim(raw)
  case trimmed == "" {
    True -> Error(Empty)
    False ->
      case string.split_once(trimmed, "@") {
        Ok(#(local, domain)) ->
          case
            local != ""
            && string.contains(domain, ".")
            && !string.contains(trimmed, " ")
          {
            True -> Ok(trimmed)
            False -> Error(InvalidFormat)
          }
        Error(Nil) -> Error(InvalidFormat)
      }
  }
}
