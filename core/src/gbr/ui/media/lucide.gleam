//// GBR: UI Media Lucide — Icones vetoriais 100% offline (zero npm).

import gleam/list

import lustre/attribute as attr
import lustre/element.{type Element}

import gbr/ui/media/svg

/// Fabrica canonica de icone vetorial 24x24 estilo Lucide (`aria-hidden`).
pub fn icon(size: Int, draws: List(String)) -> Element(msg) {
  let paths =
    list.map(draws, fn(draw) {
      svg.new_path(draw)
      |> svg.with_path_fill("none")
      |> svg.with_path_stroke("currentColor")
      |> svg.with_path_stroke_width("2")
      |> svg.with_path_stroke_linecap("round")
      |> svg.with_path_stroke_linejoin("round")
    })

  svg.new(size, size)
  |> svg.with_fill("none")
  |> svg.with_path(paths)
  |> svg.view(
    [
      attr.attribute("viewBox", "0 0 24 24"),
      attr.attribute("aria-hidden", "true"),
      attr.class("shrink-0"),
    ],
    [],
  )
}

pub fn search(size: Int) -> Element(msg) {
  icon(size, [
    "M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14z",
    "M21 21l-4.35-4.35",
  ])
}

pub fn plus(size: Int) -> Element(msg) {
  icon(size, ["M12 5v14", "M5 12h14"])
}

pub fn minus(size: Int) -> Element(msg) {
  icon(size, ["M5 12h14"])
}

pub fn trash(size: Int) -> Element(msg) {
  icon(size, ["M3 6h18", "M8 6V4h8v2", "M6 6l1 14h10l1-14"])
}

pub fn close(size: Int) -> Element(msg) {
  icon(size, ["M18 6L6 18", "M6 6l12 12"])
}

pub fn check(size: Int) -> Element(msg) {
  icon(size, ["M20 6L9 17l-5-5"])
}

pub fn check_circle(size: Int) -> Element(msg) {
  icon(size, [
    "M22 11.08V12a10 10 0 1 1-5.93-9.14",
    "M22 4 12 14.01l-3-3",
  ])
}

pub fn alert(size: Int) -> Element(msg) {
  icon(size, [
    "M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94"
      <> "a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z",
    "M12 9v4",
    "M12 17h.01",
  ])
}

pub fn printer(size: Int) -> Element(msg) {
  icon(size, [
    "M6 9V2h12v7",
    "M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16"
      <> "a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2",
    "M6 14h12v8H6z",
  ])
}

pub fn share(size: Int) -> Element(msg) {
  icon(size, [
    "M18 8a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "M6 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "M18 22a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
    "M8.59 13.51l6.83 3.98",
    "M15.41 6.51l-6.82 3.98",
  ])
}

pub fn copy(size: Int) -> Element(msg) {
  icon(size, [
    "M9 9h11v11H9z",
    "M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1",
  ])
}

pub fn sun(size: Int) -> Element(msg) {
  icon(size, [
    "M12 7a5 5 0 1 0 0 10 5 5 0 0 0 0-10z",
    "M12 1v2",
    "M12 21v2",
    "M4.22 4.22l1.42 1.42",
    "M18.36 18.36l1.42 1.42",
    "M1 12h2",
    "M21 12h2",
    "M4.22 19.78l1.42-1.42",
    "M18.36 5.64l1.42-1.42",
  ])
}

pub fn moon(size: Int) -> Element(msg) {
  icon(size, ["M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"])
}

pub fn chevron_left(size: Int) -> Element(msg) {
  icon(size, ["m15 18-6-6 6-6"])
}

pub fn chevron_right(size: Int) -> Element(msg) {
  icon(size, ["m9 18 6-6-6-6"])
}

pub fn chevron_up(size: Int) -> Element(msg) {
  icon(size, ["m18 15-6-6-6 6"])
}

pub fn chevron_down(size: Int) -> Element(msg) {
  icon(size, ["m6 9 6 6 6-6"])
}

pub fn chevron_double_left(size: Int) -> Element(msg) {
  icon(size, ["m11 17-5-5 5-5", "m18 17-5-5 5-5"])
}

pub fn chevron_double_right(size: Int) -> Element(msg) {
  icon(size, ["m6 17 5-5-5-5", "m13 17 5-5-5-5"])
}

pub fn refresh(size: Int) -> Element(msg) {
  icon(size, [
    "M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8",
    "M3 3v5h5",
    "M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16",
    "M16 16h5v5",
  ])
}

pub fn lock(size: Int) -> Element(msg) {
  icon(size, [
    "M5 11h14v10H5z",
    "M7 11V7a5 5 0 0 1 10 0v4",
  ])
}

pub fn clock(size: Int) -> Element(msg) {
  icon(size, [
    "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20z",
    "M12 6v6l4 2",
  ])
}

pub fn arrow_right(size: Int) -> Element(msg) {
  icon(size, ["M5 12h14", "m12 5 7 7-7 7"])
}

pub fn menu(size: Int) -> Element(msg) {
  icon(size, ["M4 6h16", "M4 12h16", "M4 18h16"])
}

pub fn sparkles(size: Int) -> Element(msg) {
  icon(size, [
    "M12 3l1.9 5.8a2 2 0 0 0 1.3 1.3L21 12l-5.8 1.9"
    <> "a2 2 0 0 0-1.3 1.3L12 21l-1.9-5.8"
    <> "a2 2 0 0 0-1.3-1.3L3 12l5.8-1.9"
    <> "a2 2 0 0 0 1.3-1.3z",
  ])
}

pub fn shield(size: Int) -> Element(msg) {
  icon(size, ["M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"])
}

pub fn wifi_off(size: Int) -> Element(msg) {
  icon(size, [
    "M1 1l22 22",
    "M16.72 11.06A10.94 10.94 0 0 1 19 12.55",
    "M5 12.55a10.94 10.94 0 0 1 5.17-2.39",
    "M10.71 5.05A16 16 0 0 1 22.58 9",
    "M1.42 9a15.91 15.91 0 0 1 4.7-2.88",
    "M8.53 16.11a6 6 0 0 1 6.95 0",
    "M12 20h.01",
  ])
}

pub fn zap(size: Int) -> Element(msg) {
  icon(size, ["M13 2 3 14h9l-1 8 10-12h-9l1-8z"])
}

pub fn external_link(size: Int) -> Element(msg) {
  icon(size, [
    "M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6",
    "M15 3h6v6",
    "M10 14 21 3",
  ])
}

pub fn globe(size: Int) -> Element(msg) {
  icon(size, [
    "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20z",
    "M2 12h20",
    "M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10"
      <> " 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z",
  ])
}

pub fn message_circle(size: Int) -> Element(msg) {
  icon(size, [
    "M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7"
    <> " 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7"
    <> "a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6"
    <> " 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z",
  ])
}

pub fn star(size: Int) -> Element(msg) {
  icon(size, [
    "m12 2 3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77"
    <> "l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z",
  ])
}

pub fn layers(size: Int) -> Element(msg) {
  icon(size, [
    "m12 2 10 5-10 5-10-5z",
    "m2 17 10 5 10-5",
    "m2 12 10 5 10-5",
  ])
}

pub fn store(size: Int) -> Element(msg) {
  icon(size, [
    "M3 7h18v13H3z",
    "M3 7l2-4h14l2 4",
    "M9 14h6",
  ])
}

pub fn smartphone(size: Int) -> Element(msg) {
  icon(size, ["M7 2h10a2 2 0 0 1 2 2v16a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V4z"])
}

pub fn credit_card(size: Int) -> Element(msg) {
  icon(size, ["M2 5h20v14H2z", "M2 10h20"])
}

pub fn download(size: Int) -> Element(msg) {
  icon(size, [
    "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4",
    "m7 10 5 5 5-5",
    "M12 15V3",
  ])
}

pub fn upload(size: Int) -> Element(msg) {
  icon(size, [
    "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4",
    "m17 8-5-5-5 5",
    "M12 3v12",
  ])
}
