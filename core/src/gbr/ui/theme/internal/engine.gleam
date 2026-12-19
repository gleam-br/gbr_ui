//// GBR: UI Theme Engine Module — Interpretador deterministico do vocabulario.
////
//// Ordem imutavel de precedencia:
//// base -> positioning -> size -> shape -> elevation -> stacking -> design ->
//// overrides

import gleam/list

/// Lista de design tokens.
pub type Tokens(token) =
  List(token)

/// Representacao opaca do motor de composicao de tokens.
pub opaque type UIEngine(token) {
  UIEngine(
    base: Tokens(token),
    design: Tokens(token),
    size: Tokens(token),
    shape: Tokens(token),
    elevation: Tokens(token),
    stacking: Tokens(token),
    positioning: Tokens(token),
    overrides: Tokens(token),
  )
}

/// Cria uma nova instancia do motor com tokens base.
pub fn new(base: Tokens(token)) -> UIEngine(token) {
  UIEngine(
    base:,
    design: [],
    size: [],
    shape: [],
    elevation: [],
    stacking: [],
    positioning: [],
    overrides: [],
  )
}

/// Define os tokens de tamanho.
pub fn with_size(
  engine: UIEngine(token),
  size: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, size:)
}

/// Define os tokens de formato de superficie.
pub fn with_shape(
  engine: UIEngine(token),
  shape: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, shape:)
}

/// Define os tokens de elevacao.
pub fn with_elevation(
  engine: UIEngine(token),
  elevation: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, elevation:)
}

/// Define os tokens de empilhamento no eixo Z.
pub fn with_stacking(
  engine: UIEngine(token),
  stacking: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, stacking:)
}

/// Define os tokens de variante, aparencia e estado.
pub fn with_design(
  engine: UIEngine(token),
  design: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, design:)
}

/// Define os tokens de posicionamento e alinhamento.
pub fn with_positioning(
  engine: UIEngine(token),
  positioning: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, positioning:)
}

/// Define os tokens finais de override (maior precedencia).
pub fn with_overrides(
  engine: UIEngine(token),
  overrides: Tokens(token),
) -> UIEngine(token) {
  UIEngine(..engine, overrides:)
}

/// Resolve o vocabulario em uma lista ordenada de tokens.
pub fn resolve(engine: UIEngine(token)) -> Tokens(token) {
  let UIEngine(
    base:,
    design:,
    size:,
    shape:,
    elevation:,
    stacking:,
    positioning:,
    overrides:,
  ) = engine

  list.flatten([
    base,
    positioning,
    size,
    shape,
    elevation,
    stacking,
    design,
    overrides,
  ])
}
