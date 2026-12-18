//// GBR: UI Theme Module — Vocabulario Visual e Design Token Algebrico.
////
//// Separa explicitamente:
//// - `Style`: intencao semantica pura (dados comparaveis, sem closures).
//// - `Recipe(token)`: mapa CVA estatico e reutilizavel entre renders.
//// - `UITheme(token)`: composicao de `Style` + `Recipe(token)` avaliada
////   deterministicamente pelo `engine`.

import gleam/list
import gleam/option.{type Option, None, Some}

import gbr/ui/theme/internal/engine

/// Tema composto por intencao semantica (`Style`) e receita (`Recipe`).
pub opaque type UITheme(token) {
  UITheme(style: Style, recipe: Recipe(token))
}

/// Intencao semantica pura (comparavel, testavel, zero closures).
pub type Style {
  Style(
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

/// Receita CVA estatica que traduz dimensoes do vocabulario em tokens.
pub opaque type Recipe(token) {
  Recipe(
    base: fn() -> List(token),
    size: fn(UISize) -> List(token),
    shape: fn(UIShape) -> List(token),
    stacking: fn(UIStacking) -> List(token),
    elevation: fn(UIElevation) -> List(token),
    layout: fn(UILayout) -> List(token),
    design: fn(UIVariant, UIAppearance, UIState) -> List(token),
  )
}

/// Variante semantica de um elemento.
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

/// Aparencia (material/tinta) de um elemento.
pub type UIAppearance {
  AppearanceDefault
  AppearanceFilled
  AppearanceGhost
  AppearanceLight
  AppearanceOutline
}

/// Estado temporal/interativo de um elemento.
pub type UIState {
  StateIdle
  StateLoading
  StateDisabled
  StatePressed
}

/// Formato da superficie de um elemento.
pub type UIShape {
  Shape(UISizeLayout)
  ShapeRounded
  ShapePill
  ShapeCircle
  ShapeSharp
}

/// Escala de tamanho de um elemento.
pub type UISize {
  SizeXxl
  SizeXl
  SizeLg
  SizeMd
  SizeSm
  SizeXs
  SizeXxs
}

/// Controle de empilhamento no eixo Z.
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

/// Elevacao fisica (sombra/profundidade) de um elemento.
pub type UIElevation {
  ElevationFlat(Option(UISizeLayout))
  ElevationInner(Option(UISizeLayout))
  ElevationThin(Option(UISizeLayout))
  ElevationLow(Option(UISizeLayout))
  ElevationMedium(Option(UISizeLayout))
  ElevationHigh(Option(UISizeLayout))
}

/// Estrategia de posicionamento no layout.
pub type UILayout {
  LayoutFlow(UIFlow)
  LayoutAbsolute(UIAbsolute)
}

/// Direcao absoluta de um elemento.
pub type UIAbsolute {
  Axis(horizontal: UIAlignment, vertical: UIAlignment)
  AxisX(UIAlignment)
  AxisY(UIAlignment)
}

/// Uniao de justify-content (main) e align-content/items (cross).
pub type UIFlow {
  Main(justify: UIAlignment)
  CrossItems(align: UIAlignment)
  CrossContent(align: UIAlignment)
  Flow(main: UIAlignment, cross_content: UIAlignment, cross_items: UIAlignment)
  FlowItems(main: UIAlignment, cross_items: UIAlignment)
  FlowContent(main: UIAlignment, cross_content: UIAlignment)
}

/// Opcoes de alinhamento em um eixo generico.
pub type UIAlignment {
  Start
  End
  Center
  SpaceBetween
  SpaceAround
  SpaceEvenly
  Stretch
}

/// Tupla auxiliar para tamanho e posicionamento.
pub type UISizeLayout =
  #(UISize, UILayout)

// --- Construtores -----------------------------------------------------------

/// Estilo semantico padrao (neutro e sem dimensoes opcionais).
pub fn style_default() -> Style {
  Style(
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

/// Cria uma receita CVA vazia.
pub fn recipe_new() -> Recipe(token) {
  Recipe(
    base: fn() { [] },
    design: fn(_v, _a, _s) { [] },
    stacking: fn(_st) { [] },
    elevation: fn(_el) { [] },
    size: fn(_sz) { [] },
    shape: fn(_sh) { [] },
    layout: fn(_ly) { [] },
  )
}

/// Cria um tema neutro com receita vazia.
pub fn new() -> UITheme(token) {
  UITheme(style: style_default(), recipe: recipe_new())
}

/// Cria um tema aplicando uma receita reutilizavel sobre o estilo padrao.
pub fn from_recipe(recipe: Recipe(token)) -> UITheme(token) {
  UITheme(style: style_default(), recipe:)
}

/// Cria um tema a partir de estilo e receita explicitos.
pub fn from_style_recipe(
  style: Style,
  recipe: Recipe(token),
) -> UITheme(token) {
  UITheme(style:, recipe:)
}

// --- Leitura & Avaliacao ----------------------------------------------------

/// Retorna o `Style` puro do tema.
pub fn style(theme: UITheme(token)) -> Style {
  let UITheme(style:, ..) = theme
  style
}

/// Retorna a `Recipe` do tema.
pub fn recipe(theme: UITheme(token)) -> Recipe(token) {
  let UITheme(recipe:, ..) = theme
  recipe
}

/// Aplica o tema a um construtor de elemento visual generico.
pub fn view(
  apply theme: UITheme(token),
  in to_element: fn(List(token)) -> a,
) -> a {
  theme |> paint |> to_element
}

/// Avalia o tema em tokens ordenados segundo a precedencia do `engine`.
pub fn paint(theme: UITheme(token)) -> List(token) {
  let UITheme(style:, recipe:) = theme
  let Style(
    variant:,
    appearance:,
    state:,
    size:,
    shape:,
    stacking:,
    elevation:,
    layout:,
  ) = style
  let Recipe(
    base:,
    size: size_fn,
    shape: shape_fn,
    stacking: stack_fn,
    elevation: elev_fn,
    layout: layout_fn,
    design: design_fn,
  ) = recipe

  engine.new(base())
  |> engine.with_design(design_fn(variant, appearance, state))
  |> engine.with_size(resolve_option(size, size_fn))
  |> engine.with_shape(resolve_option(shape, shape_fn))
  |> engine.with_stacking(resolve_option(stacking, stack_fn))
  |> engine.with_elevation(resolve_option(elevation, elev_fn))
  |> engine.with_positioning(resolve_option(layout, layout_fn))
  |> engine.resolve()
}

// --- Mutadores de Style -----------------------------------------------------

pub fn with_style(theme: UITheme(token), style: Style) -> UITheme(token) {
  UITheme(..theme, style:)
}

pub fn with_variant(
  theme: UITheme(token),
  variant variant: UIVariant,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, variant:))
}

pub fn with_appearance(
  theme: UITheme(token),
  appearance appearance: UIAppearance,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, appearance:))
}

pub fn with_state(
  theme: UITheme(token),
  state state: UIState,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, state:))
}

pub fn with_design(
  theme: UITheme(token),
  variant variant: UIVariant,
  appearance appearance: UIAppearance,
  state state: UIState,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, variant:, appearance:, state:))
}

pub fn with_size(
  theme: UITheme(token),
  size size: Option(UISize),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, size:))
}

pub fn with_shape(
  theme: UITheme(token),
  shape shape: Option(UIShape),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, shape:))
}

pub fn with_elevation(
  theme: UITheme(token),
  elevation: Option(UIElevation),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, elevation:))
}

pub fn with_stacking(
  theme: UITheme(token),
  stacking stacking: Option(UIStacking),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, stacking:))
}

pub fn with_layout(
  theme: UITheme(token),
  layout layout: Option(UILayout),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, layout:))
}

pub fn with_size_default(
  theme: UITheme(token),
  size: UISize,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.size, size)
  UITheme(..theme, style: Style(..theme.style, size: Some(resolved)))
}

pub fn with_shape_default(
  theme: UITheme(token),
  shape: UIShape,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.shape, shape)
  UITheme(..theme, style: Style(..theme.style, shape: Some(resolved)))
}

pub fn with_elevation_default(
  theme: UITheme(token),
  elevation: UIElevation,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.elevation, elevation)
  UITheme(..theme, style: Style(..theme.style, elevation: Some(resolved)))
}

pub fn with_stacking_default(
  theme: UITheme(token),
  stacking: UIStacking,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.stacking, stacking)
  UITheme(..theme, style: Style(..theme.style, stacking: Some(resolved)))
}

// --- Mutadores e Composicao de Recipe ---------------------------------------

pub fn recipe_base(
  recipe: Recipe(token),
  base: fn() -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, base:)
}

pub fn recipe_design(
  recipe: Recipe(token),
  design: fn(UIVariant, UIAppearance, UIState) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, design:)
}

pub fn recipe_size(
  recipe: Recipe(token),
  size: fn(UISize) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, size:)
}

pub fn recipe_shape(
  recipe: Recipe(token),
  shape: fn(UIShape) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, shape:)
}

pub fn recipe_elevation(
  recipe: Recipe(token),
  elevation: fn(UIElevation) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, elevation:)
}

pub fn recipe_stacking(
  recipe: Recipe(token),
  stacking: fn(UIStacking) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, stacking:)
}

pub fn recipe_layout(
  recipe: Recipe(token),
  layout: fn(UILayout) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, layout:)
}

/// Anexa tokens ao final da base da receita sem sobrescrever tokens existentes.
pub fn recipe_append_base(
  recipe: Recipe(token),
  extra: List(token),
) -> Recipe(token) {
  let prev = recipe.base
  Recipe(..recipe, base: fn() { list.append(prev(), extra) })
}

/// Antecede tokens a base da receita preservando precedencia de tokens do
/// chamador.
pub fn recipe_prepend_base(
  recipe: Recipe(token),
  prefix: List(token),
) -> Recipe(token) {
  let prev = recipe.base
  Recipe(..recipe, base: fn() { list.append(prefix, prev()) })
}

/// Substitui a receita do tema preservando o `Style` atual.
pub fn with_recipe(
  theme: UITheme(token),
  recipe: Recipe(token),
) -> UITheme(token) {
  UITheme(..theme, recipe:)
}

/// Anexa tokens a base do tema sem destruir tokens anteriores.
pub fn append_base(
  theme: UITheme(token),
  extra: List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: recipe_append_base(theme.recipe, extra))
}

/// Antecede tokens estruturais a base do tema preservando overrides do usuario.
pub fn prepend_base(
  theme: UITheme(token),
  prefix: List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: recipe_prepend_base(theme.recipe, prefix))
}

pub fn with_base_to_tokens(
  theme: UITheme(token),
  base: fn() -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, base:))
}

pub fn with_design_to_tokens(
  theme: UITheme(token),
  design: fn(UIVariant, UIAppearance, UIState) -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, design:))
}

pub fn with_stacking_to_tokens(
  theme: UITheme(token),
  stacking: fn(UIStacking) -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, stacking:))
}

pub fn with_elevation_to_tokens(
  theme: UITheme(token),
  elevation: fn(UIElevation) -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, elevation:))
}

pub fn with_size_to_tokens(
  theme: UITheme(token),
  size: fn(UISize) -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, size:))
}

pub fn with_shape_to_tokens(
  theme: UITheme(token),
  shape: fn(UIShape) -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, shape:))
}

pub fn with_layout_to_tokens(
  theme: UITheme(token),
  layout: fn(UILayout) -> List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: Recipe(..theme.recipe, layout:))
}

// --- Internal ---------------------------------------------------------------

fn resolve_option(
  value: Option(a),
  to_tokens: fn(a) -> List(token),
) -> List(token) {
  option.map(value, to_tokens)
  |> option.unwrap([])
}
