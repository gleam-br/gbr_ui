//// GBR: UI Theme Module — Vocabulario Visual e Design Token Algebrico.
////
//// Separa explicitamente:
//// - `Style`: intencao semantica pura (dados comparaveis, sem closures).
//// - `Recipe(token)`: mapa CVA estatico e reutilizavel entre renders.
//// - `overrides`: tokens locais com precedencia maxima sobre `design`.
//// - `UITheme(token)`: composicao de `Style` + `Recipe(token)` + `overrides`.

import gleam/list
import gleam/option.{type Option, None, Some}

import gbr/ui/theme/internal/engine

/// Tema composto por intencao (`Style`), receita (`Recipe`) e `overrides`.
pub opaque type UITheme(token) {
  UITheme(style: Style, recipe: Recipe(token), overrides: List(token))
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
    base: List(token),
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
    base: [],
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
  UITheme(style: style_default(), recipe: recipe_new(), overrides: [])
}

/// Cria um tema aplicando uma receita reutilizavel sobre o estilo padrao.
pub fn from_recipe(recipe: Recipe(token)) -> UITheme(token) {
  UITheme(style: style_default(), recipe:, overrides: [])
}

/// Cria um tema a partir de estilo e receita explicitos.
pub fn from_style_recipe(
  style: Style,
  recipe: Recipe(token),
) -> UITheme(token) {
  UITheme(style:, recipe:, overrides: [])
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

/// Retorna os tokens finais de override do tema.
pub fn overrides(theme: UITheme(token)) -> List(token) {
  let UITheme(overrides:, ..) = theme
  overrides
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
  let UITheme(style:, recipe:, overrides:) = theme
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

  engine.new(base)
  |> engine.with_design(design_fn(variant, appearance, state))
  |> engine.with_size(resolve_option(size, size_fn))
  |> engine.with_shape(resolve_option(shape, shape_fn))
  |> engine.with_stacking(resolve_option(stacking, stack_fn))
  |> engine.with_elevation(resolve_option(elevation, elev_fn))
  |> engine.with_positioning(resolve_option(layout, layout_fn))
  |> engine.with_overrides(overrides)
  |> engine.resolve()
}

// --- Mutadores de Style -----------------------------------------------------

/// Substitui o `Style` semantico preservando receita e overrides.
pub fn with_style(theme: UITheme(token), style: Style) -> UITheme(token) {
  UITheme(..theme, style:)
}

/// Define a variante semantica.
pub fn with_variant(
  theme: UITheme(token),
  variant variant: UIVariant,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, variant:))
}

/// Define a aparencia visual.
pub fn with_appearance(
  theme: UITheme(token),
  appearance appearance: UIAppearance,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, appearance:))
}

/// Define o estado interativo.
pub fn with_state(
  theme: UITheme(token),
  state state: UIState,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, state:))
}

/// Define variante, aparencia e estado em uma chamada.
pub fn with_design(
  theme: UITheme(token),
  variant variant: UIVariant,
  appearance appearance: UIAppearance,
  state state: UIState,
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, variant:, appearance:, state:))
}

/// Define o tamanho semantico.
pub fn with_size(
  theme: UITheme(token),
  size size: Option(UISize),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, size:))
}

/// Define o formato de superficie.
pub fn with_shape(
  theme: UITheme(token),
  shape shape: Option(UIShape),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, shape:))
}

/// Define a elevacao fisica.
pub fn with_elevation(
  theme: UITheme(token),
  elevation: Option(UIElevation),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, elevation:))
}

/// Define o empilhamento no eixo Z.
pub fn with_stacking(
  theme: UITheme(token),
  stacking stacking: Option(UIStacking),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, stacking:))
}

/// Define o posicionamento no layout.
pub fn with_layout(
  theme: UITheme(token),
  layout layout: Option(UILayout),
) -> UITheme(token) {
  UITheme(..theme, style: Style(..theme.style, layout:))
}

/// Define tamanho padrao apenas quando ausente.
pub fn with_size_default(
  theme: UITheme(token),
  size: UISize,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.size, size)
  UITheme(..theme, style: Style(..theme.style, size: Some(resolved)))
}

/// Define formato padrao apenas quando ausente.
pub fn with_shape_default(
  theme: UITheme(token),
  shape: UIShape,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.shape, shape)
  UITheme(..theme, style: Style(..theme.style, shape: Some(resolved)))
}

/// Define elevacao padrao apenas quando ausente.
pub fn with_elevation_default(
  theme: UITheme(token),
  elevation: UIElevation,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.elevation, elevation)
  UITheme(..theme, style: Style(..theme.style, elevation: Some(resolved)))
}

/// Define empilhamento padrao apenas quando ausente.
pub fn with_stacking_default(
  theme: UITheme(token),
  stacking: UIStacking,
) -> UITheme(token) {
  let resolved = option.unwrap(theme.style.stacking, stacking)
  UITheme(..theme, style: Style(..theme.style, stacking: Some(resolved)))
}

// --- Mutadores e Composicao de Recipe ---------------------------------------

/// Define a lista base da receita diretamente (zero closure).
pub fn recipe_with_base(
  recipe: Recipe(token),
  base: List(token),
) -> Recipe(token) {
  Recipe(..recipe, base:)
}

/// Define a base da receita avaliando a funcao uma unica vez.
pub fn recipe_base(
  recipe: Recipe(token),
  base: fn() -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, base: base())
}

/// Define o mapeador de design (variante, aparencia, estado).
pub fn recipe_design(
  recipe: Recipe(token),
  design: fn(UIVariant, UIAppearance, UIState) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, design:)
}

/// Define o mapeador de tamanho.
pub fn recipe_size(
  recipe: Recipe(token),
  size: fn(UISize) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, size:)
}

/// Define o mapeador de formato.
pub fn recipe_shape(
  recipe: Recipe(token),
  shape: fn(UIShape) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, shape:)
}

/// Define o mapeador de elevacao.
pub fn recipe_elevation(
  recipe: Recipe(token),
  elevation: fn(UIElevation) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, elevation:)
}

/// Define o mapeador de empilhamento Z.
pub fn recipe_stacking(
  recipe: Recipe(token),
  stacking: fn(UIStacking) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, stacking:)
}

/// Define o mapeador de layout.
pub fn recipe_layout(
  recipe: Recipe(token),
  layout: fn(UILayout) -> List(token),
) -> Recipe(token) {
  Recipe(..recipe, layout:)
}

/// Anexa tokens diretamente a base da receita (sem closures aninhadas).
pub fn recipe_append_base(
  recipe: Recipe(token),
  extra: List(token),
) -> Recipe(token) {
  Recipe(..recipe, base: list.append(recipe.base, extra))
}

/// Antecede tokens diretamente a base da receita (sem closures aninhadas).
pub fn recipe_prepend_base(
  recipe: Recipe(token),
  prefix: List(token),
) -> Recipe(token) {
  Recipe(..recipe, base: list.append(prefix, recipe.base))
}

/// Combina duas receitas aditivamente em todos os 7 slots sem perda.
pub fn recipe_merge(a: Recipe(token), b: Recipe(token)) -> Recipe(token) {
  Recipe(
    base: list.append(a.base, b.base),
    size: fn(sz) { list.append(a.size(sz), b.size(sz)) },
    shape: fn(sh) { list.append(a.shape(sh), b.shape(sh)) },
    stacking: fn(st) { list.append(a.stacking(st), b.stacking(st)) },
    elevation: fn(el) { list.append(a.elevation(el), b.elevation(el)) },
    layout: fn(ly) { list.append(a.layout(ly), b.layout(ly)) },
    design: fn(v, p, s) { list.append(a.design(v, p, s), b.design(v, p, s)) },
  )
}

/// Substitui a receita do tema preservando o `Style` e `overrides` atuais.
pub fn with_recipe(
  theme: UITheme(token),
  recipe: Recipe(token),
) -> UITheme(token) {
  UITheme(..theme, recipe:)
}

/// Mescla uma receita de extensao ao tema preservando mapeadores estruturais.
pub fn merge_recipe(
  theme: UITheme(token),
  ext: Recipe(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: recipe_merge(theme.recipe, ext))
}

/// Anexa tokens a base estrutural do tema sem destruir tokens anteriores.
pub fn append_base(
  theme: UITheme(token),
  extra: List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: recipe_append_base(theme.recipe, extra))
}

/// Antecede tokens estruturais a base do tema.
pub fn prepend_base(
  theme: UITheme(token),
  prefix: List(token),
) -> UITheme(token) {
  UITheme(..theme, recipe: recipe_prepend_base(theme.recipe, prefix))
}

/// Substitui os tokens de override do tema (maior precedencia no `engine`).
pub fn with_overrides(
  theme: UITheme(token),
  overrides: List(token),
) -> UITheme(token) {
  UITheme(..theme, overrides:)
}

/// Anexa tokens de override que sempre vencem `base`, `size` e `design`.
pub fn append_tokens(
  theme: UITheme(token),
  extra: List(token),
) -> UITheme(token) {
  UITheme(..theme, overrides: list.append(theme.overrides, extra))
}

// --- Internal ---------------------------------------------------------------

fn resolve_option(
  value: Option(a),
  to_tokens: fn(a) -> List(token),
) -> List(token) {
  option.map(value, to_tokens)
  |> option.unwrap([])
}
