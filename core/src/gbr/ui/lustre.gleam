//// GBR: UI Theme Lustre — Conversor canonico `UITheme(UILustre) -> Element`.
////
//// Unifica `Class` e `Classes` em uma unica passagem deterministica de
//// deduplicacao e ordenacao de classes Tailwind, omitindo `class=""` vazio.

import gleam/list
import gleam/string

import lustre/attribute as a
import lustre/element
import lustre/element/html as h

import gbr/ui/lustre/internal/tailwind_sort
import gbr/ui/theme.{type Recipe, type UITheme}

/// Design tokens convertidos para atributos Lustre.
pub type UILustre {
  Classes(List(#(String, Bool)))
  Styles(List(#(String, String)))
  Style(String, String)
  Class(String)
  Attribute(String, String)
  Empty
}

/// Converte um `UITheme(UILustre)` em um `element.Element(a)`.
pub fn to_lustre(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
  builder: fn(List(a.Attribute(a)), List(element.Element(a))) ->
    element.Element(a),
) -> element.Element(a) {
  use tokens <- theme.view(theme)

  let class = sort_tailwind_classes(tokens)
  let non_class_attrs =
    tokens
    |> list.filter_map(non_class_attribute)
    |> list.append(attributes)

  let final_attrs = case class {
    "" -> non_class_attrs
    cls -> [a.class(cls), ..non_class_attrs]
  }

  builder(final_attrs, elements)
}

/// Extrai, deduplica e ordena classes de tokens `Class` e `Classes` ativos.
pub fn sort_tailwind_classes(tokens: List(UILustre)) -> String {
  let all_classes = extract_classes(tokens, [])
  tailwind_sort.sort_class_strings(all_classes)
}

/// Atalho conciso para criar um `UITheme(UILustre)` com classes estaticas.
pub fn styled(class: String) -> UITheme(UILustre) {
  from_class(class)
}

/// Cria um `UITheme(UILustre)` a partir de uma string de classes Tailwind.
pub fn from_class(class: String) -> UITheme(UILustre) {
  theme.new()
  |> theme.with_base_to_tokens(fn() { [Class(class)] })
}

/// Cria um `UITheme(UILustre)` a partir de pares condicionais de classes.
pub fn from_classes(classes: List(#(String, Bool))) -> UITheme(UILustre) {
  theme.new()
  |> theme.with_base_to_tokens(fn() { [Classes(classes)] })
}

/// Cria um `UITheme(UILustre)` a partir de estilos inline.
pub fn from_styles(styles: List(#(String, String))) -> UITheme(UILustre) {
  theme.new()
  |> theme.with_base_to_tokens(fn() {
    use #(name, value) <- list.map(styles)
    Style(name, value)
  })
}

/// Cria um `UITheme(UILustre)` a partir de atributos HTML genericos.
pub fn from_attributes(
  attributes: List(#(String, String)),
) -> UITheme(UILustre) {
  theme.new()
  |> theme.with_base_to_tokens(fn() {
    use #(name, value) <- list.map(attributes)
    Attribute(name, value)
  })
}

/// Cria uma `Recipe(UILustre)` estatica a partir de uma string de classes.
pub fn recipe_class(class: String) -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_base(fn() { [Class(class)] })
}

/// Cria uma `Recipe(UILustre)` a partir de pares condicionais de classes.
pub fn recipe_classes(classes: List(#(String, Bool))) -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_base(fn() { [Classes(classes)] })
}

// --- Wrappers HTML Semânticos -----------------------------------------------

pub fn text(content: String) -> element.Element(a) {
  h.text(content)
}

pub fn div(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.div)
}

pub fn main(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.main)
}

pub fn dialog(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.dialog)
}

pub fn header(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.header)
}

pub fn section(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.section)
}

pub fn footer(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.footer)
}

pub fn article(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.article)
}

pub fn aside(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.aside)
}

pub fn nav(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.nav)
}

pub fn details(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.details)
}

pub fn summary(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.summary)
}

pub fn ul(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.ul)
}

pub fn li(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.li)
}

pub fn h1(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.h1)
}

pub fn h2(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.h2)
}

pub fn h3(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.h3)
}

pub fn h4(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.h4)
}

pub fn h5(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.h5)
}

pub fn h6(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.h6)
}

pub fn pre(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.pre)
}

pub fn span(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.span)
}

pub fn label(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.label)
}

pub fn p(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.p)
}

pub fn small(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.small)
}

pub fn strong(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.strong)
}

pub fn hr(theme, attributes) {
  to_lustre(theme, attributes, [], fn(attrs, _) { h.hr(attrs) })
}

pub fn caption(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.caption)
}

pub fn figure(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.figure)
}

pub fn sub(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.sub)
}

pub fn kbd(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.kbd)
}

pub fn samp(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.samp)
}

pub fn code(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.code)
}

pub fn legend(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.legend)
}

pub fn fieldset(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.fieldset)
}

pub fn form(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.form)
}

pub fn img(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, [], fn(attrs, _) { h.img(attrs) })
}

pub fn svg(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
  elements: List(element.Element(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, elements, h.svg)
}

pub fn table(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.table)
}

pub fn thead(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.thead)
}

pub fn tbody(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.tbody)
}

pub fn tfoot(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.tfoot)
}

pub fn th(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.th)
}

pub fn tr(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.tr)
}

pub fn td(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.td)
}

pub fn input(
  theme: UITheme(UILustre),
  attributes: List(a.Attribute(a)),
) -> element.Element(a) {
  to_lustre(theme, attributes, [], fn(attrs, _) { h.input(attrs) })
}

pub fn select(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.select)
}

pub fn optgroup(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.optgroup)
}

pub fn option(theme, attributes, value) {
  to_lustre(theme, attributes, [], fn(attrs, _) { h.option(attrs, value) })
}

pub fn textarea(theme, content, attributes) {
  to_lustre(theme, attributes, [], fn(attrs, _) { h.textarea(attrs, content) })
}

pub fn button(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.button)
}

pub fn a(theme, attributes, elements) {
  to_lustre(theme, attributes, elements, h.a)
}

// --- Internal ---------------------------------------------------------------

fn non_class_attribute(token: UILustre) -> Result(a.Attribute(msg), Nil) {
  case token {
    Styles(pairs) -> Ok(a.styles(pairs))
    Style(key, value) -> Ok(a.style(key, value))
    Attribute(key, value) -> Ok(a.attribute(key, value))
    Class(_) | Classes(_) | Empty -> Error(Nil)
  }
}

fn extract_classes(tokens: List(UILustre), acc: List(String)) -> List(String) {
  case tokens {
    [] -> acc
    [Class(classes_str), ..rest] -> {
      let parts = string.split(classes_str, on: " ")
      extract_classes(rest, tailwind_sort.push_classes(parts, acc))
    }
    [Classes(pairs), ..rest] -> {
      let next_acc =
        list.fold(pairs, acc, fn(inner_acc, pair) {
          let #(cls, enabled) = pair
          case enabled {
            True ->
              tailwind_sort.push_classes(string.split(cls, on: " "), inner_acc)
            False -> inner_acc
          }
        })
      extract_classes(rest, next_acc)
    }
    [_, ..rest] -> extract_classes(rest, acc)
  }
}
