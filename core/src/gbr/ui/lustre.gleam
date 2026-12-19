//// GBR: UI Theme Lustre — Conversor canonico `UITheme(UILustre) -> Element`.
////
//// Unifica `Class` e `Classes` em uma unica passagem O(1)/token de merge e
//// ordenacao de classes Tailwind, omitindo `class=""` vazio.

import gleam/list
import gleam/string

import lustre/attribute as a
import lustre/element.{type Element}
import lustre/element/html as h

import gbr/ui/lustre/internal/tailwind_merge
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

type T =
  UITheme(UILustre)

type Attrs(m) =
  List(a.Attribute(m))

type Els(m) =
  List(Element(m))

/// Converte um `UITheme(UILustre)` em um `element.Element(msg)`.
pub fn to_lustre(
  theme: T,
  attributes: Attrs(m),
  elements: Els(m),
  builder: fn(Attrs(m), Els(m)) -> Element(m),
) -> Element(m) {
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

/// Extrai, mescla conflitos (last-write-wins) e ordena classes Tailwind.
pub fn sort_tailwind_classes(tokens: List(UILustre)) -> String {
  extract_classes(tokens, [])
  |> tailwind_merge.merge_reversed_classes()
}

/// Alias semantico para `sort_tailwind_classes`.
pub fn merge_classes(tokens: List(UILustre)) -> String {
  sort_tailwind_classes(tokens)
}

/// Atalho conciso para criar um `UITheme(UILustre)` com classes estaticas.
pub fn styled(class: String) -> T {
  from_class(class)
}

/// Cria um `UITheme(UILustre)` a partir de uma string de classes Tailwind.
pub fn from_class(class: String) -> T {
  theme.from_recipe(recipe_class(class))
}

/// Cria um `UITheme(UILustre)` a partir de pares condicionais de classes.
pub fn from_classes(classes: List(#(String, Bool))) -> T {
  theme.from_recipe(recipe_classes(classes))
}

/// Cria um `UITheme(UILustre)` a partir de estilos inline.
pub fn from_styles(styles: List(#(String, String))) -> T {
  let tokens =
    list.map(styles, fn(pair) {
      let #(name, value) = pair
      Style(name, value)
    })
  theme.from_recipe(recipe_tokens(tokens))
}

/// Cria um `UITheme(UILustre)` a partir de atributos HTML genericos.
pub fn from_attributes(attributes: List(#(String, String))) -> T {
  let tokens =
    list.map(attributes, fn(pair) {
      let #(name, value) = pair
      Attribute(name, value)
    })
  theme.from_recipe(recipe_tokens(tokens))
}

/// Cria uma `Recipe(UILustre)` a partir de uma lista estatica de tokens.
pub fn recipe_tokens(tokens: List(UILustre)) -> Recipe(UILustre) {
  theme.recipe_new()
  |> theme.recipe_with_base(tokens)
}

/// Cria uma `Recipe(UILustre)` estatica a partir de uma string de classes.
pub fn recipe_class(class: String) -> Recipe(UILustre) {
  recipe_tokens([Class(class)])
}

/// Cria uma `Recipe(UILustre)` a partir de pares condicionais de classes.
pub fn recipe_classes(classes: List(#(String, Bool))) -> Recipe(UILustre) {
  recipe_tokens([Classes(classes)])
}

// --- Wrappers HTML Semanticos -----------------------------------------------

/// No de texto puro Lustre.
pub fn text(content: String) -> Element(m) {
  h.text(content)
}

pub fn div(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.div)
}

pub fn main(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.main)
}

pub fn dialog(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.dialog)
}

pub fn header(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.header)
}

pub fn section(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.section)
}

pub fn footer(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.footer)
}

pub fn article(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.article)
}

pub fn aside(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.aside)
}

pub fn nav(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.nav)
}

pub fn details(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.details)
}

pub fn summary(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.summary)
}

pub fn ul(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.ul)
}

pub fn ol(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.ol)
}

pub fn li(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.li)
}

pub fn dl(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.dl)
}

pub fn dt(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.dt)
}

pub fn dd(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.dd)
}

pub fn h1(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.h1)
}

pub fn h2(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.h2)
}

pub fn h3(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.h3)
}

pub fn h4(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.h4)
}

pub fn h5(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.h5)
}

pub fn h6(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.h6)
}

pub fn blockquote(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.blockquote)
}

pub fn cite(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.cite)
}

pub fn time(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.time)
}

pub fn address(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.address)
}

pub fn pre(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.pre)
}

pub fn span(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.span)
}

pub fn label(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.label)
}

pub fn p(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.p)
}

pub fn small(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.small)
}

pub fn strong(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.strong)
}

pub fn em(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.em)
}

pub fn mark(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.mark)
}

pub fn hr(t: T, attrs: Attrs(m)) -> Element(m) {
  to_lustre(t, attrs, [], fn(at, _) { h.hr(at) })
}

pub fn caption(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.caption)
}

pub fn figure(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.figure)
}

pub fn picture(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.picture)
}

pub fn source(t: T, attrs: Attrs(m)) -> Element(m) {
  to_lustre(t, attrs, [], fn(at, _) { h.source(at) })
}

pub fn video(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.video)
}

pub fn sub(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.sub)
}

pub fn kbd(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.kbd)
}

pub fn samp(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.samp)
}

pub fn code(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.code)
}

pub fn legend(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.legend)
}

pub fn fieldset(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.fieldset)
}

pub fn form(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.form)
}

pub fn img(t: T, attrs: Attrs(m)) -> Element(m) {
  to_lustre(t, attrs, [], fn(at, _) { h.img(at) })
}

pub fn svg(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.svg)
}

pub fn table(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.table)
}

pub fn thead(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.thead)
}

pub fn tbody(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.tbody)
}

pub fn tfoot(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.tfoot)
}

pub fn th(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.th)
}

pub fn tr(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.tr)
}

pub fn td(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.td)
}

pub fn input(t: T, attrs: Attrs(m)) -> Element(m) {
  to_lustre(t, attrs, [], fn(at, _) { h.input(at) })
}

pub fn select(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.select)
}

pub fn optgroup(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.optgroup)
}

pub fn option(t: T, attrs: Attrs(m), label: String) -> Element(m) {
  to_lustre(t, attrs, [], fn(at, _) { h.option(at, label) })
}

/// Wrapper padronizado `(theme, attributes, content)`.
pub fn textarea(t: T, attrs: Attrs(m), content: String) -> Element(m) {
  to_lustre(t, attrs, [], fn(at, _) { h.textarea(at, content) })
}

pub fn button(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.button)
}

pub fn a(t: T, attrs: Attrs(m), els: Els(m)) -> Element(m) {
  to_lustre(t, attrs, els, h.a)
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
      extract_classes(rest, tailwind_merge.push_classes(parts, acc))
    }
    [Classes(pairs), ..rest] -> {
      let next_acc =
        list.fold(pairs, acc, fn(inner_acc, pair) {
          let #(cls, enabled) = pair
          case enabled {
            True ->
              tailwind_merge.push_classes(string.split(cls, on: " "), inner_acc)
            False -> inner_acc
          }
        })
      extract_classes(rest, next_acc)
    }
    [_, ..rest] -> extract_classes(rest, acc)
  }
}
