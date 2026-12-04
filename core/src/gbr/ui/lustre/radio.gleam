//// GBR: UI Lustre Radio

import gleam/option.{type Option, None, Some}

import lustre/attribute as a

import gbr/ui/lustre/input

/// Dados de controle do radio button.
pub opaque type Model {
  Model(input: input.Model, checked: Option(Bool))
}

/// Cria um novo radio button com identificador único e utiliza o nome do grupo
/// de radio buttons ele pertence.
/// - id: Identificador único do radio button.
/// - name: Nome do grupo que este radio button faz parte.
pub fn new(id, name) {
  let input =
    input.new(id)
    |> input.with_name(name)
    |> input.with_type(input.Radio)

  Model(input:, checked: None)
}

pub fn with_id(model, id) {
  Model(..model, input: input.with_id(model.input, id))
}

pub fn with_name(model, name) {
  Model(..model, input: input.with_name(model.input, name))
}

/// Altera se radio está checado ou não.
pub fn with_checked(radio, checked) {
  Model(..radio, checked: Some(checked))
}

/// Altera o radio para intocado, útil para limpar fomulários.
pub fn without_checked(radio) {
  Model(..radio, checked: None)
}

///
pub fn view(radio, attributes) {
  let Model(input:, checked:) = radio

  let checked =
    checked
    |> option.map(a.checked)
    |> option.unwrap(a.none())

  input.view(input, [checked, ..attributes])
}
