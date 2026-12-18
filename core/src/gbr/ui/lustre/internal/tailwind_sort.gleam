//// Canonical Tailwind class bucket-sorting helper for `gbr/ui/lustre`.
////
//// Precedencia deterministica:
//// Layout -> Sizing -> Typography -> Colors -> Other -> States

import gleam/list
import gleam/string

type Buckets {
  Buckets(
    layout: List(String),
    sizing: List(String),
    typography: List(String),
    colors: List(String),
    states: List(String),
    other: List(String),
  )
}

/// Ordena e deduplica uma lista de strings de classes Tailwind.
pub fn sort_class_strings(all_classes: List(String)) -> String {
  let unique_classes =
    all_classes
    |> list.reverse()
    |> list.unique()

  let empty = Buckets([], [], [], [], [], [])
  bucket_sort(unique_classes, empty)
}

/// Acumula tokens de classe ignorando entradas vazias.
pub fn push_classes(classes: List(String), acc: List(String)) -> List(String) {
  case classes {
    [] -> acc
    [class, ..rest] ->
      case string.trim(class) {
        "" -> push_classes(rest, acc)
        trimmed -> push_classes(rest, [trimmed, ..acc])
      }
  }
}

fn bucket_sort(classes: List(String), acc: Buckets) -> String {
  case classes {
    [] -> format_buckets(acc)
    [class, ..rest] -> bucket_sort(rest, classify_and_add(class, acc))
  }
}

fn format_buckets(buckets: Buckets) -> String {
  list.flatten([
    list.reverse(buckets.layout),
    list.reverse(buckets.sizing),
    list.reverse(buckets.typography),
    list.reverse(buckets.colors),
    list.reverse(buckets.other),
    list.reverse(buckets.states),
  ])
  |> string.join(" ")
}

fn classify_and_add(class: String, buckets: Buckets) -> Buckets {
  case string.contains(class, ":") {
    True -> Buckets(..buckets, states: [class, ..buckets.states])
    False -> classify_base_class(class, buckets)
  }
}

fn classify_base_class(class: String, buckets: Buckets) -> Buckets {
  case is_layout_class(class) {
    True -> Buckets(..buckets, layout: [class, ..buckets.layout])
    False ->
      case is_sizing_class(class) {
        True -> Buckets(..buckets, sizing: [class, ..buckets.sizing])
        False -> classify_visual_class(class, buckets)
      }
  }
}

fn classify_visual_class(class: String, buckets: Buckets) -> Buckets {
  case is_typography_class(class) {
    True -> Buckets(..buckets, typography: [class, ..buckets.typography])
    False ->
      case is_color_class(class) {
        True -> Buckets(..buckets, colors: [class, ..buckets.colors])
        False -> Buckets(..buckets, other: [class, ..buckets.other])
      }
  }
}

fn has_any_prefix(class: String, prefixes: List(String)) -> Bool {
  list.any(prefixes, fn(prefix) { string.starts_with(class, prefix) })
}

fn is_layout_class(class: String) -> Bool {
  has_any_prefix(class, [
    "flex", "inline-flex", "grid", "inline-grid", "block", "inline-block",
    "inline", "hidden", "absolute", "relative", "fixed", "sticky", "static",
    "inset-", "top-", "bottom-", "left-", "right-", "z-", "overflow-", "items-",
    "justify-", "content-", "self-", "shrink", "grow",
  ])
}

fn is_sizing_class(class: String) -> Bool {
  has_any_prefix(class, [
    "w-", "h-", "size-", "m-", "mx-", "my-", "mt-", "mb-", "ml-", "mr-", "-m",
    "p-", "px-", "py-", "pt-", "pb-", "pl-", "pr-", "gap-", "space-", "min-",
    "max-", "basis-", "aspect-",
  ])
}

fn is_typography_class(class: String) -> Bool {
  case string.starts_with(class, "text-") {
    True -> is_text_typography(class)
    False ->
      has_any_prefix(class, [
        "font-",
        "leading-",
        "tracking-",
        "whitespace-",
        "truncate",
        "uppercase",
        "lowercase",
        "capitalize",
        "tabular-nums",
      ])
  }
}

fn is_text_typography(class: String) -> Bool {
  list.contains(
    [
      "text-xs",
      "text-sm",
      "text-base",
      "text-lg",
      "text-xl",
      "text-2xl",
      "text-3xl",
      "text-4xl",
      "text-5xl",
      "text-6xl",
      "text-left",
      "text-center",
      "text-right",
      "text-justify",
      "text-wrap",
      "text-nowrap",
      "text-balance",
      "text-pretty",
      "text-ellipsis",
      "text-clip",
    ],
    class,
  )
  || string.starts_with(class, "text-[")
}

fn is_color_class(class: String) -> Bool {
  has_any_prefix(class, [
    "bg-",
    "text-",
    "border",
    "shadow-",
    "ring-",
    "outline-",
    "accent-",
    "fill-",
    "stroke-",
    "opacity-",
  ])
}
