//// Canonical Tailwind CSS v4 O(1) conflict-merging & bucket-sorting engine.
////
//// Pipeline single-pass right-to-left (last-write-wins):
//// 1. Separa variantes (`hover:`, `md:`, `dark:`) fora de `[...]`.
//// 2. Classifica o utilitario em O(1) via `string.split_once(util, "-")`.
//// 3. Bloqueia conflitos e supergrupos shorthand via `gleam/set.Set`.
//// 4. Emite nos buckets: Layout -> Sizing -> Typography -> Colors -> Other ->
////    States sem precisar inverter listas no final.

import gleam/set.{type Set}
import gleam/string

type Bucket {
  Layout
  Sizing
  Typography
  Colors
  Other
}

type Buckets {
  Buckets(
    layout: List(String),
    sizing: List(String),
    typography: List(String),
    colors: List(String),
    other: List(String),
    states: List(String),
  )
}

type Info {
  Info(bucket: Bucket, key: String, p1: String, p2: String)
}

/// Mescla, resolve conflitos (last-write-wins) e ordena classes Tailwind.
pub fn merge_class_strings(all_classes: List(String)) -> String {
  case all_classes {
    [] -> ""
    [single] -> single
    classes -> merge_loop(classes, set.new(), empty_buckets())
  }
}

/// Mescla classes ja acumuladas em ordem reversa (right-to-left direto).
pub fn merge_reversed_classes(reversed_classes: List(String)) -> String {
  case reversed_classes {
    [] -> ""
    [single] -> single
    classes -> merge_loop(classes, set.new(), empty_buckets())
  }
}

/// Acumula tokens de classe ignorando entradas vazias (ordem reversa).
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

// --- Internal Merge Loop ----------------------------------------------------

fn empty_buckets() -> Buckets {
  Buckets([], [], [], [], [], [])
}

fn merge_loop(
  reversed: List(String),
  seen: Set(String),
  acc: Buckets,
) -> String {
  case reversed {
    [] -> format_buckets(acc)
    [class, ..rest] -> {
      let #(variant, util) = split_variant_and_util(class)
      let info = classify_util(util)
      let full_key = scoped_key(variant, info.key)
      case is_blocked(seen, variant, info, full_key) {
        True -> merge_loop(rest, seen, acc)
        False -> {
          let next_seen = set.insert(seen, full_key)
          let next_acc = add_to_bucket(acc, variant, info.bucket, class)
          merge_loop(rest, next_seen, next_acc)
        }
      }
    }
  }
}

fn is_blocked(
  seen: Set(String),
  variant: String,
  info: Info,
  full_key: String,
) -> Bool {
  set.contains(seen, full_key)
  || has_parent(seen, variant, info.p1)
  || has_parent(seen, variant, info.p2)
}

fn has_parent(seen: Set(String), variant: String, parent: String) -> Bool {
  case parent {
    "" -> False
    p -> set.contains(seen, scoped_key(variant, p))
  }
}

fn scoped_key(variant: String, key: String) -> String {
  case variant {
    "" -> key
    v -> v <> "\t" <> key
  }
}

fn add_to_bucket(
  buckets: Buckets,
  variant: String,
  bucket: Bucket,
  class: String,
) -> Buckets {
  case variant {
    "" ->
      case bucket {
        Layout -> Buckets(..buckets, layout: [class, ..buckets.layout])
        Sizing -> Buckets(..buckets, sizing: [class, ..buckets.sizing])
        Typography ->
          Buckets(..buckets, typography: [class, ..buckets.typography])
        Colors -> Buckets(..buckets, colors: [class, ..buckets.colors])
        Other -> Buckets(..buckets, other: [class, ..buckets.other])
      }
    _ -> Buckets(..buckets, states: [class, ..buckets.states])
  }
}

fn format_buckets(buckets: Buckets) -> String {
  let parts =
    []
    |> append_non_empty(buckets.states)
    |> append_non_empty(buckets.other)
    |> append_non_empty(buckets.colors)
    |> append_non_empty(buckets.typography)
    |> append_non_empty(buckets.sizing)
    |> append_non_empty(buckets.layout)

  string.join(parts, " ")
}

fn append_non_empty(acc: List(String), items: List(String)) -> List(String) {
  case items {
    [] -> acc
    _ -> prepend_all(items, acc)
  }
}

fn prepend_all(items: List(String), acc: List(String)) -> List(String) {
  case items {
    [] -> acc
    [head, ..tail] -> [head, ..prepend_all(tail, acc)]
  }
}

// --- O(1) Variant Splitter --------------------------------------------------

fn split_variant_and_util(class: String) -> #(String, String) {
  case string.contains(class, ":") {
    False -> #("", class)
    True -> {
      let last_colon = find_top_level_colon(class, 0, 0, -1)
      case last_colon < 0 {
        True -> #("", class)
        False -> #(
          string.slice(class, 0, last_colon + 1),
          string.drop_start(class, last_colon + 1),
        )
      }
    }
  }
}

fn find_top_level_colon(
  input: String,
  index: Int,
  depth: Int,
  last_found: Int,
) -> Int {
  case string.pop_grapheme(input) {
    Error(Nil) -> last_found
    Ok(#(ch, rest)) -> {
      let #(next_depth, next_found) = case ch {
        "[" -> #(depth + 1, last_found)
        "]" -> #(depth - 1, last_found)
        ":" if depth == 0 -> #(depth, index)
        _ -> #(depth, last_found)
      }
      find_top_level_colon(rest, index + 1, next_depth, next_found)
    }
  }
}

// --- O(1) Utility Classifier ------------------------------------------------

fn classify_util(util: String) -> Info {
  let clean = case string.starts_with(util, "-") {
    True -> string.drop_start(util, 1)
    False -> util
  }
  case string.split_once(clean, "-") {
    Error(Nil) -> classify_single_word(util)
    Ok(#(stem, rest)) -> classify_stem(util, stem, rest)
  }
}

fn classify_single_word(util: String) -> Info {
  case util {
    "flex" | "grid" | "block" | "inline" | "hidden" | "table" | "contents" ->
      Info(Layout, "disp", "", "")
    "relative" | "absolute" | "fixed" | "sticky" | "static" ->
      Info(Layout, "pos", "", "")
    "grow" -> Info(Layout, "grow", "", "")
    "shrink" -> Info(Layout, "shrink", "", "")
    "truncate" -> Info(Typography, "t-ovf", "", "")
    "uppercase" | "lowercase" | "capitalize" ->
      Info(Typography, "t-xfm", "", "")
    "italic" -> Info(Typography, "f-sty", "", "")
    "underline" | "overline" -> Info(Typography, "t-dec", "", "")
    "border" -> Info(Colors, "bd-w", "", "")
    "rounded" -> Info(Other, "rnd", "", "")
    "shadow" -> Info(Colors, "shd", "", "")
    "antialiased" -> Info(Typography, "smooth", "", "")
    _ -> Info(Other, "e:" <> util, "", "")
  }
}

fn classify_stem(util: String, stem: String, rest: String) -> Info {
  case stem {
    "p" -> Info(Sizing, "p", "", "")
    "px" -> Info(Sizing, "px", "p", "")
    "py" -> Info(Sizing, "py", "p", "")
    "pt" -> Info(Sizing, "pt", "py", "p")
    "pb" -> Info(Sizing, "pb", "py", "p")
    "pl" -> Info(Sizing, "pl", "px", "p")
    "pr" -> Info(Sizing, "pr", "px", "p")
    "m" -> Info(Sizing, "m", "", "")
    "mx" -> Info(Sizing, "mx", "m", "")
    "my" -> Info(Sizing, "my", "m", "")
    "mt" -> Info(Sizing, "mt", "my", "m")
    "mb" -> Info(Sizing, "mb", "my", "m")
    "ml" -> Info(Sizing, "ml", "mx", "m")
    "mr" -> Info(Sizing, "mr", "mx", "m")
    "w" -> Info(Sizing, "w", "", "")
    "h" -> Info(Sizing, "h", "", "")
    "size" -> Info(Sizing, "size", "", "")
    "basis" -> Info(Sizing, "basis", "", "")
    "aspect" -> Info(Sizing, "aspect", "", "")
    "min" -> classify_minmax(util, "min", rest)
    "max" -> classify_minmax(util, "max", rest)
    "gap" -> classify_axis_group(Sizing, "gap", rest)
    "space" -> classify_axis_group(Sizing, "spc", rest)
    _ -> classify_stem_visual(util, stem, rest)
  }
}

fn classify_stem_visual(util: String, stem: String, rest: String) -> Info {
  case stem {
    "inline" -> classify_inline(util, rest)
    "flex" -> classify_flex(util, rest)
    "grid" -> classify_grid(util, rest)
    "justify" -> Info(Layout, "just", "", "")
    "items" -> Info(Layout, "items", "", "")
    "content" -> Info(Layout, "cont", "", "")
    "self" -> Info(Layout, "self", "", "")
    "place" -> Info(Layout, "place", "", "")
    "z" -> Info(Layout, "z", "", "")
    "overflow" -> classify_axis_group(Layout, "ovf", rest)
    "inset" -> classify_axis_group(Layout, "ins", rest)
    "top" -> Info(Layout, "top", "", "")
    "right" -> Info(Layout, "right", "", "")
    "bottom" -> Info(Layout, "bottom", "", "")
    "left" -> Info(Layout, "left", "", "")
    "shrink" -> Info(Layout, "shrink", "", "")
    "grow" -> Info(Layout, "grow", "", "")
    "text" -> classify_text(rest)
    "font" -> classify_font(util, rest)
    "leading" -> Info(Typography, "lead", "", "")
    "tracking" -> Info(Typography, "track", "", "")
    "whitespace" -> Info(Typography, "ws", "", "")
    "tabular" -> Info(Typography, "e:" <> util, "", "")
    _ -> classify_stem_paint(util, stem, rest)
  }
}

fn classify_stem_paint(util: String, stem: String, rest: String) -> Info {
  case stem {
    "bg" -> classify_bg(util, rest)
    "border" -> classify_border(rest)
    "rounded" -> classify_rounded(rest)
    "shadow" -> Info(Colors, "shd", "", "")
    "opacity" -> Info(Colors, "opac", "", "")
    "ring" -> Info(Colors, "ring", "", "")
    "outline" -> Info(Colors, "outl", "", "")
    "accent" -> Info(Colors, "acc", "", "")
    "fill" -> Info(Colors, "fill", "", "")
    "stroke" -> Info(Colors, "strk", "", "")
    "cursor" -> Info(Other, "cur", "", "")
    "select" -> Info(Other, "sel", "", "")
    "pointer" -> Info(Other, "ptr", "", "")
    "translate" -> classify_axis_group(Other, "tr", rest)
    _ -> Info(Other, "e:" <> util, "", "")
  }
}

fn classify_minmax(util: String, prefix: String, rest: String) -> Info {
  case string.split_once(rest, "-") {
    Ok(#("w", _)) -> Info(Sizing, prefix <> "-w", "", "")
    Ok(#("h", _)) -> Info(Sizing, prefix <> "-h", "", "")
    _ -> Info(Other, "e:" <> util, "", "")
  }
}

fn classify_axis_group(bucket: Bucket, base: String, rest: String) -> Info {
  case rest {
    "x" -> Info(bucket, base <> "-x", base, "")
    "y" -> Info(bucket, base <> "-y", base, "")
    _ ->
      case string.split_once(rest, "-") {
        Ok(#("x", _)) -> Info(bucket, base <> "-x", base, "")
        Ok(#("y", _)) -> Info(bucket, base <> "-y", base, "")
        _ -> Info(bucket, base, "", "")
      }
  }
}

fn classify_inline(util: String, rest: String) -> Info {
  case rest {
    "flex" | "grid" | "block" -> Info(Layout, "disp", "", "")
    _ -> Info(Other, "e:" <> util, "", "")
  }
}

fn classify_flex(util: String, rest: String) -> Info {
  case rest {
    "row" | "row-reverse" | "col" | "col-reverse" ->
      Info(Layout, "f-dir", "", "")
    "wrap" | "wrap-reverse" | "nowrap" -> Info(Layout, "f-wrap", "", "")
    "1" | "auto" | "initial" | "none" -> Info(Layout, "f-sh", "", "")
    _ -> Info(Layout, "e:" <> util, "", "")
  }
}

fn classify_grid(util: String, rest: String) -> Info {
  case string.split_once(rest, "-") {
    Ok(#("cols", _)) -> Info(Layout, "g-cols", "", "")
    Ok(#("rows", _)) -> Info(Layout, "g-rows", "", "")
    Ok(#("flow", _)) -> Info(Layout, "g-flow", "", "")
    _ -> Info(Layout, "e:" <> util, "", "")
  }
}

fn classify_text(rest: String) -> Info {
  case rest {
    "xs"
    | "sm"
    | "base"
    | "lg"
    | "xl"
    | "2xl"
    | "3xl"
    | "4xl"
    | "5xl"
    | "6xl"
    | "7xl"
    | "8xl"
    | "9xl" -> Info(Typography, "f-sz", "", "")
    "left" | "center" | "right" | "justify" | "start" | "end" ->
      Info(Typography, "t-aln", "", "")
    "wrap" | "nowrap" | "balance" | "pretty" ->
      Info(Typography, "t-wrp", "", "")
    "ellipsis" | "clip" -> Info(Typography, "t-ovf", "", "")
    _ -> classify_text_arbitrary(rest)
  }
}

fn classify_text_arbitrary(rest: String) -> Info {
  case string.starts_with(rest, "[") {
    True ->
      case string.contains(rest, "px") || string.contains(rest, "rem") {
        True -> Info(Typography, "f-sz", "", "")
        False -> Info(Colors, "t-clr", "", "")
      }
    False -> Info(Colors, "t-clr", "", "")
  }
}

fn classify_font(util: String, rest: String) -> Info {
  case rest {
    "thin"
    | "extralight"
    | "light"
    | "normal"
    | "medium"
    | "semibold"
    | "bold"
    | "extrabold"
    | "black" -> Info(Typography, "f-wt", "", "")
    "sans" | "serif" | "mono" -> Info(Typography, "f-fam", "", "")
    _ -> Info(Typography, "e:" <> util, "", "")
  }
}

fn classify_bg(util: String, rest: String) -> Info {
  case rest {
    "cover" | "contain" | "auto" -> Info(Colors, "bg-sz", "", "")
    "center" | "top" | "bottom" | "left" | "right" ->
      Info(Colors, "bg-pos", "", "")
    "no-repeat" | "repeat" -> Info(Colors, "bg-rep", "", "")
    _ ->
      case
        string.starts_with(rest, "gradient")
        || string.starts_with(rest, "linear")
        || string.starts_with(rest, "radial")
      {
        True -> Info(Colors, "e:" <> util, "", "")
        False -> Info(Colors, "bg-clr", "", "")
      }
  }
}

fn classify_border(rest: String) -> Info {
  case rest {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" ->
      Info(Colors, "bd-w", "", "")
    "solid" | "dashed" | "dotted" | "double" | "hidden" | "none" ->
      Info(Colors, "bd-sty", "", "")
    "t" | "r" | "b" | "l" | "x" | "y" -> Info(Colors, "bd-" <> rest, "bd-w", "")
    _ ->
      case string.split_once(rest, "-") {
        Ok(#("t", _))
        | Ok(#("r", _))
        | Ok(#("b", _))
        | Ok(#("l", _))
        | Ok(#("x", _))
        | Ok(#("y", _)) -> Info(Colors, "bd-s:" <> rest, "", "")
        _ -> Info(Colors, "bd-clr", "", "")
      }
  }
}

fn classify_rounded(rest: String) -> Info {
  case string.split_once(rest, "-") {
    Ok(#(side, _)) ->
      case side {
        "t"
        | "r"
        | "b"
        | "l"
        | "tl"
        | "tr"
        | "bl"
        | "br"
        | "s"
        | "e"
        | "ss"
        | "se"
        | "es"
        | "ee" -> Info(Other, "rnd-" <> side, "rnd", "")
        _ -> Info(Other, "rnd", "", "")
      }
    Error(Nil) -> Info(Other, "rnd", "", "")
  }
}
