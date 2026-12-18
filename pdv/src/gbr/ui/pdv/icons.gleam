//// GBR: UI PDV Icons — Icones vetoriais SVG offline especificos de PDV.
////
//// Icones universais de UI vivem em `gbr/ui/lustre/svg/lucide`.

import lustre/element.{type Element}

import gbr/ui/lustre/svg/lucide

pub fn pos(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M3 7h18v13H3z",
    "M3 7l2-4h14l2 4",
    "M9 14h6",
  ])
}

pub fn orders(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10"
      <> "a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2",
    "M9 3h6v4H9z",
    "M9 12h6",
    "M9 16h4",
  ])
}

pub fn cashier(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M2 7h20v10H2z",
    "M12 12a2 2 0 1 0 0.001 0z",
    "M6 12h.01",
    "M18 12h.01",
  ])
}

pub fn insights(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M3 3v18h18",
    "M7 16v-5",
    "M12 16V8",
    "M17 16v-8",
  ])
}

pub fn settings(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M3 9l9-6 9 6v11a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z",
    "M9 21V12h6v9",
  ])
}

pub fn flask(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M9 3h6",
    "M10 3v6l-5 9a2 2 0 0 0 1.7 3h10.6a2 2 0 0 0 1.7-3l-5-9V3",
  ])
}

pub fn cart(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M6 6h15l-1.5 9h-12z",
    "M6 6L5 3H2",
    "M9 20a1 1 0 1 0 0.001 0z",
    "M18 20a1 1 0 1 0 0.001 0z",
  ])
}

pub fn qr(size: Int) -> Element(msg) {
  lucide.icon(size, [
    "M3 3h7v7H3z",
    "M14 3h7v7h-7z",
    "M3 14h7v7H3z",
    "M14 14h3v3h-3z",
    "M18 18h3v3h-3z",
  ])
}
