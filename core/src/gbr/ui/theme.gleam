//// GBR: UI Theme Module — Vocabulário Visual e Design Token Algébrico.

import gleam/option.{type Option, None, Some}

import gbr/ui/theme/internal/engine

/// Dados para construir um tema a partir dos design tokens algébricos.
pub opaque type UITheme(tokens) {
  UITheme(painter: UIPainter, builder: UIBuilder(tokens))
}

type UIPainter {
  UIPainter(
    variant: UIVariant,
    appearance: UIAppearance,
    state: UIState,
    size: Option(UISize),
    shape: Option(UIShape),
    stacking: Option(UIStacking),
    elevation: Option(UIElevation),
    layout: Option(UILayout),
  )
}

type UIBuilder(token) {
  UIBuilder(
    base_to_tokens: fn() -> List(token),
    size_to_tokens: fn(UISize) -> List(token),
    shape_to_tokens: fn(UIShape) -> List(token),
    stacking_to_tokens: fn(UIStacking) -> List(token),
    elevation_to_tokens: fn(UIElevation) -> List(token),
    layout_to_tokens: fn(UILayout) -> List(token),
    design_to_tokens: fn(UIVariant, UIAppearance, UIState) -> List(token),
  )
}

/// Variante semântica de um elemento.
pub type UIVariant {
  VariantDefault
  VariantPrimary
  VariantSecondary
  VariantTertiary
  VariantSuccess
  VariantWarning
  VariantError
  VariantInfo
}

/// Aparência de um elemento.
pub type UIAppearance {
  AppearanceDefault
  AppearanceFilled
  AppearanceGhost
  AppearanceLight
  AppearanceOutline
}

/// Estado de um elemento.
pub type UIState {
  StateIdle
  StateLoading
  StateDisabled
  StatePressed
}

/// Formato da superfície de um elemento.
pub type UIShape {
  Shape(UISizeLayout)
  ShapeRounded
  ShapePill
  ShapeCircle
  ShapeSharp
}

/// Escala do tamanho de um elemento.
pub type UISize {
  SizeXxl
  SizeXl
  SizeLg
  SizeMd
  SizeSm
  SizeXs
  SizeXxs
}

/// Controlar o empilhamento dos elementos no eixo Z.
pub type UIStacking {
  StackBase
  StackFloat
  StackSticky
  StackDropdown
  StackOverlay
  StackModal
  StackToast
  StackTooltip
  StackAuto
}

/// Sensação de elevação (sombra) de um elemento.
pub type UIElevation {
  ElevationFlat(Option(UISizeLayout))
  ElevationInner(Option(UISizeLayout))
  ElevationThin(Option(UISizeLayout))
  ElevationLow(Option(UISizeLayout))
  ElevationMedium(Option(UISizeLayout))
  ElevationHigh(Option(UISizeLayout))
}

/// Estratégia de posicionamento no layout.
pub type UILayout {
  LayoutFlow(UIFlow)
  LayoutAbsolute(UIAbsolute)
}

/// Direção absoluta de um elemento.
pub type UIAbsolute {
  Axis(horizontal: UIAlignment, vertical: UIAlignment)
  AxisX(UIAlignment)
  AxisY(UIAlignment)
}

/// União de justify-content (main) e align-content/items (cross).
pub type UIFlow {
  Main(justify: UIAlignment)
  CrossItems(align: UIAlignment)
  CrossContent(align: UIAlignment)
  Flow(main: UIAlignment, cross_content: UIAlignment, cross_items: UIAlignment)
  FlowItems(main: UIAlignment, cross_items: UIAlignment)
  FlowContent(main: UIAlignment, cross_content: UIAlignment)
}

/// Opções de alinhamento em um eixo genérico.
pub type UIAlignment {
  Start
  End
  Center
  SpaceBetween
  SpaceAround
  SpaceEvenly
  Stretch
}

/// Tipo auxiliar para juntar tamanho e localização de um elemento visual.
///
pub type UISizeLayout =
  #(UISize, UILayout)

// -- Api ---------------------------------------------------------------------

/// Aplica o tema a um construtor de elemento visual genérico.
/// - apply: Aplica o UITheme e converte para tokens genéricos.
/// - in: Na função que constroi o elemento a partir dos tokens genéricos.
pub fn view(
  apply theme: UITheme(token),
  in to_element: fn(List(token)) -> a,
) -> a {
  theme |> paint |> to_element
}

/// Converte o tema em tokens de design, utilizando o construtor de tokens.
pub fn paint(theme: UITheme(token)) -> List(token) {
  let UITheme(painter:, builder:) = theme
  let UIPainter(
    variant:,
    appearance:,
    state:,
    size:,
    shape:,
    stacking:,
    elevation:,
    layout:,
  ) = painter
  let UIBuilder(
    base_to_tokens:,
    size_to_tokens:,
    shape_to_tokens:,
    stacking_to_tokens:,
    elevation_to_tokens:,
    layout_to_tokens:,
    design_to_tokens:,
  ) = builder

  engine.new(base_to_tokens())
  |> engine.with_design(design_to_tokens(variant, appearance, state))
  |> engine.with_size(resolve_option(size, size_to_tokens))
  |> engine.with_shape(resolve_option(shape, shape_to_tokens))
  |> engine.with_stacking(resolve_option(stacking, stacking_to_tokens))
  |> engine.with_elevation(resolve_option(elevation, elevation_to_tokens))
  |> engine.with_positioning(resolve_option(layout, layout_to_tokens))
  |> engine.resolve()
}

/// Cria novo tema e motor de elementos visuais estilizados.
pub fn new() -> UITheme(tokens) {
  UITheme(painter: painter(), builder: builder())
}

pub fn with_variant(
  theme: UITheme(tokens),
  variant variant: UIVariant,
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, variant:))
}

pub fn with_appearance(
  theme: UITheme(tokens),
  appearance appearance: UIAppearance,
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, appearance:))
}

pub fn with_state(
  theme: UITheme(tokens),
  state state: UIState,
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, state:))
}

pub fn with_design(
  theme: UITheme(tokens),
  variant variant: UIVariant,
  appearance appearance: UIAppearance,
  state state: UIState,
) -> UITheme(tokens) {
  UITheme(
    ..theme,
    painter: UIPainter(..theme.painter, variant:, appearance:, state:),
  )
}

pub fn with_size(
  theme: UITheme(tokens),
  size size: Option(UISize),
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, size:))
}

pub fn with_shape(
  theme: UITheme(tokens),
  shape shape: Option(UIShape),
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, shape:))
}

pub fn with_elevation(
  theme: UITheme(tokens),
  elevation: Option(UIElevation),
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, elevation:))
}

pub fn with_stacking(
  theme: UITheme(tokens),
  stacking stacking: Option(UIStacking),
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, stacking:))
}

pub fn with_layout(
  theme: UITheme(tokens),
  layout layout: Option(UILayout),
) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, layout:))
}

pub fn without_design(theme) {
  with_design(theme, VariantDefault, AppearanceDefault, StateIdle)
}

pub fn without_stacking(theme: UITheme(tokens)) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, stacking: None))
}

pub fn without_elevation(theme: UITheme(tokens)) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, elevation: None))
}

pub fn without_size(theme: UITheme(tokens)) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, size: None))
}

pub fn without_shape(theme: UITheme(tokens)) -> UITheme(tokens) {
  UITheme(..theme, painter: UIPainter(..theme.painter, shape: None))
}

pub fn with_size_default(
  theme: UITheme(token),
  size: UISize,
) -> UITheme(token) {
  let size = option.unwrap(theme.painter.size, size)

  UITheme(..theme, painter: UIPainter(..theme.painter, size: Some(size)))
}

pub fn with_stacking_default(
  theme: UITheme(token),
  stacking: UIStacking,
) -> UITheme(token) {
  let stacking = option.unwrap(theme.painter.stacking, stacking)

  UITheme(
    ..theme,
    painter: UIPainter(..theme.painter, stacking: Some(stacking)),
  )
}

pub fn with_elevation_default(
  theme: UITheme(token),
  elevation: UIElevation,
) -> UITheme(token) {
  let elevation = option.unwrap(theme.painter.elevation, elevation)

  UITheme(
    ..theme,
    painter: UIPainter(..theme.painter, elevation: Some(elevation)),
  )
}

pub fn with_shape_default(
  theme: UITheme(token),
  shape: UIShape,
) -> UITheme(token) {
  let shape = option.unwrap(theme.painter.shape, shape)

  UITheme(..theme, painter: UIPainter(..theme.painter, shape: Some(shape)))
}

pub fn with_base_to_tokens(
  theme: UITheme(token),
  base_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, base_to_tokens:))
}

pub fn use_base_to_tokens(theme, map) {
  with_base_to_tokens(theme, map(theme.builder.base_to_tokens))
}

pub fn with_design_to_tokens(
  theme: UITheme(token),
  design_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, design_to_tokens:))
}

pub fn use_design_to_tokens(theme, map) {
  with_design_to_tokens(theme, map(theme.builder.design_to_tokens))
}

pub fn with_stacking_to_tokens(
  theme: UITheme(token),
  stacking_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, stacking_to_tokens:))
}

pub fn use_stackint_to_tokens(theme, map) {
  with_stacking_to_tokens(theme, map(theme.builder.stacking_to_tokens))
}

pub fn with_elevation_to_tokens(
  theme: UITheme(token),
  elevation_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, elevation_to_tokens:))
}

pub fn use_elevation_to_tokens(theme, map) {
  with_elevation_to_tokens(theme, map(theme.builder.elevation_to_tokens))
}

pub fn with_size_to_tokens(
  theme: UITheme(token),
  size_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, size_to_tokens:))
}

pub fn use_size_to_tokens(theme, map) {
  with_size_to_tokens(theme, map(theme.builder.size_to_tokens))
}

pub fn with_shape_to_tokens(
  theme: UITheme(token),
  shape_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, shape_to_tokens:))
}

pub fn use_shape_to_tokens(theme, map) {
  with_shape_to_tokens(theme, map(theme.builder.shape_to_tokens))
}

pub fn with_layout_to_tokens(
  theme: UITheme(token),
  layout_to_tokens,
) -> UITheme(token) {
  UITheme(..theme, builder: UIBuilder(..theme.builder, layout_to_tokens:))
}

pub fn use_layout_to_tokens(theme, map) {
  with_layout_to_tokens(theme, map(theme.builder.layout_to_tokens))
}

// --- Internal ---------------------------------------------------------------

/// Cria um novo painter com valores padrão.
fn painter() -> UIPainter {
  UIPainter(
    variant: VariantDefault,
    appearance: AppearanceDefault,
    state: StateIdle,
    size: None,
    shape: None,
    stacking: None,
    elevation: None,
    layout: None,
  )
}

// Cria um builder baseado em uma lista do tipo genérico `token`.
fn builder() -> UIBuilder(token) {
  UIBuilder(
    base_to_tokens: fn() { [] },
    design_to_tokens: fn(_variant, _appearance, _state) { [] },
    stacking_to_tokens: fn(_stacking) { [] },
    elevation_to_tokens: fn(_elevation) { [] },
    size_to_tokens: fn(_size) { [] },
    shape_to_tokens: fn(_shape) { [] },
    layout_to_tokens: fn(_direction) { [] },
  )
}

fn resolve_option(
  value: Option(a),
  to_tokens: fn(a) -> List(token),
) -> List(token) {
  option.map(value, to_tokens)
  |> option.unwrap([])
}
