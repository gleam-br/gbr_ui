//// 📥 UI Lustre Input

import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/string

import lustre/attribute as a
import lustre/element as el

import gbr/ui/lustre
import gbr/ui/theme

// ---------- Tipos ------------

/// Dados do input.
/// - id: O identificador único do input.
/// - type_: O tipo de input.
pub opaque type Model {
  Model(
    id: String,
    type_: Kind,
    value: Option(String),
    name: Option(String),
    required: Option(Bool),
    theme: theme.UITheme(lustre.UILustre),
  )
}

/// Criar novo input com id e tipo de texto (padrão).
/// - id: O identificador único do input.
pub fn new(id) {
  Model(
    id:,
    type_: Text,
    value: None,
    name: None,
    required: None,
    theme: theme.new(),
  )
}

/// Altera o tipo de input.
pub fn with_id(input, id) {
  Model(..input, id:)
}

/// Altera o tipo de input.
pub fn with_type(input, type_) {
  Model(..input, type_:)
}

/// Altera o nome do input.
pub fn with_name(input, name) {
  Model(..input, name: Some(name))
}

/// Altera o valor do input.
pub fn with_value(input, value) {
  Model(..input, value: string.to_option(value))
}

/// Altera o valor para intocado, usado para limpar dados dos formulários.
pub fn without_value(input) {
  Model(..input, value: None)
}

/// Transforma o tema.
pub fn with_theme(model, transform) {
  Model(..model, theme: model.theme |> transform)
}

/// Retorna o input id.
pub fn id(input) {
  let Model(id:, ..) = input
  id
}

/// Retorna o tipo do input.
pub fn type_(input) {
  let Model(type_:, ..) = input
  type_
}

/// Retorna o nome do input.
pub fn name(input) {
  let Model(name:, ..) = input
  name
}

/// Retorna se o input é obrigatório.
pub fn required(input) {
  let Model(required:, ..) = input
  required
}

/// Retorna o valor do input.
pub fn value(input) {
  let Model(value:, ..) = input
  value
}

/// O tipo de componente de input queremos representar
/// Inputs removidos e motivos:
///
pub type Kind {
  /// Input invisível, útil p/ views customizadas.
  Hidden
  /// Um controle para inserir um uma opção se seleção únicas, checkbox.
  /// O controle é feito em três estados:
  /// - None -> "Não tocado"
  /// - Some(True) -> "Tocado e checado"
  /// - Some(False) -> "Tocado e não checado"
  /// - sr_only
  Checkbox(checked: Option(Bool), sr_only: Bool)
  /// Um controle para inserir um número de telefone. Exibe um teclado
  /// telefônico em alguns dispositivos com teclados dinâmicos.
  Tel
  /// Um campo para editar um endereço de e-mail. Parece um campo de entrada
  /// de texto, mas possui parâmetros de validação e teclado compatível em
  /// navegadores e dispositivos com teclados dinâmicos.
  Email
  /// O valor padrão. Um campo de texto de linha única. As quebras de linha são
  /// removidas automaticamente do valor de entrada.
  Text
  /// Um campo de texto de linha única cujo valor está oculto. Alertará o
  /// usuário se o site não for seguro.
  Password
  /// ❌ InputRadio (Use radio.gleam focado em Bool/Enums)
  Radio
  /// Um campo para inserir um URL. Parece um campo de entrada de texto, mas
  /// possui parâmetros de validação e teclado compatível em navegadores e
  /// dispositivos com teclados dinâmicos.
  Url
  /// Um controle para especificar uma cor; abre um seletor de cores quando
  /// ativo em navegadores compatíveis.
  Color
  /// Um controle para inserir um número cujo valor exato não é importante.
  /// Exibe-se como um widget de intervalo, com o valor médio como padrão.
  /// Usado em conjunto com os controles min e max para definir o intervalo.
  /// TODO: Range merecesse um slider customizado no futuro!
  Range
  /// Um controle para inserir um número. Exibe um indicador de seleção e
  /// adiciona validação padrão. Exibe um teclado numérico em alguns
  /// dispositivos com teclados dinâmicos.
  Number(min: Option(Int), max: Option(Int))
  /// Um controle para inserir uma data (ano, mês e dia, sem hora). Abre um
  /// seletor de datas ou listas numéricas para ano, mês e dia quando ativo em
  /// navegadores compatíveis.
  Date
  /// Um controle para inserir um valor de tempo sem fuso horário.
  Time
  /// Um controle para inserir uma data composta por um número de semana-ano e
  /// um número de semana, sem fuso horário.
  Week
  /// Um campo para inserir o mês e o ano, sem fuso horário.
  Month
  /// Um controle para inserir data e hora, sem fuso horário. Abre um seletor
  /// de data ou listas numéricas para componentes de data e hora quando ativo
  /// em navegadores compatíveis.
  DateTimeLocal
  /// Um campo de texto de linha única para inserir termos de pesquisa. As
  /// quebras de linha são removidas automaticamente do valor de entrada.
  /// Pode incluir um ícone de exclusão em navegadores compatíveis, que pode
  /// ser usado para limpar o campo. Exibe um ícone de pesquisa em vez da
  /// tecla Enter em alguns dispositivos com teclados dinâmicos.
  Search
  /// Controle para inserir arquivos.
  File
}

/// Converte a representação de um input em um elemento lustre.
/// - id: Identificação do elemento input.
/// - type_: Tipo do elemento input.
/// - attributes: Atributos adicionais ao elemento input.
pub fn view(
  input: Model,
  with attributes: List(a.Attribute(msg)),
) -> el.Element(msg) {
  let Model(id:, type_:, value:, name:, required:, theme:) = input

  let attributes = attributes_by_type(type_, attributes)
  let role = attribute_role_by_type(type_)
  let value =
    value
    |> option.unwrap("")
    |> a.value
  let name =
    name
    |> option.map(a.name)
    |> option.unwrap(a.none())
  let required =
    required
    |> option.map(a.required)
    |> option.unwrap(a.none())
  let #(min, max) = case type_ {
    Number(min:, max:) -> {
      let to_attribute = fn(value, to) {
        value
        |> option.map(int.to_string)
        |> option.map(to)
        |> option.unwrap(a.none())
      }
      #(to_attribute(min, a.min), to_attribute(max, a.max))
    }
    _ -> #(a.none(), a.none())
  }

  lustre.input(theme, [
    a.id(id),
    role,
    value,
    name,
    required,
    min,
    max,
    ..attributes
  ])
}

// ----------- Auxiliares (Interno) ------------

fn attributes_by_type(type_, attributes) {
  case type_ {
    Checkbox(checked:, sr_only:) -> [
      checked
        |> option.map(a.checked)
        |> option.unwrap(a.none()),
      a.classes([#("sr-only", sr_only)]),
      ..attributes
    ]
    _ -> attributes
  }
}

/// Lustre attribute a partir do tipo de input
fn attribute_role_by_type(type_) -> a.Attribute(msg) {
  case type_ {
    Tel -> "tel"
    Email -> "email"
    Text -> "text"
    Password -> "password"
    Url -> "url"
    Color -> "color"
    Range -> "range"
    Number(_, _) -> "number"
    Date -> "date"
    Time -> "time"
    Week -> "week"
    Month -> "month"
    DateTimeLocal -> "datetime-local"
    Search -> "search"
    Radio -> "radio"
    File -> "file"
    Hidden -> "hidden"
    Checkbox(_, _) -> "checkbox"
  }
  |> a.type_()
}
