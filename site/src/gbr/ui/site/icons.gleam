//// GBR: UI Site Icons — Icones vetoriais para sites e venda direta SaaS.

import lustre/element.{type Element}

import gbr/ui/media/lucide

pub fn offline_shield(size: Int) -> Element(msg) {
  lucide.wifi_off(size)
}

pub fn fast_deploy(size: Int) -> Element(msg) {
  lucide.zap(size)
}

pub fn security(size: Int) -> Element(msg) {
  lucide.shield(size)
}

pub fn check_included(size: Int) -> Element(msg) {
  lucide.check_circle(size)
}

pub fn arrow_cta(size: Int) -> Element(msg) {
  lucide.arrow_right(size)
}

pub fn direct_chat(size: Int) -> Element(msg) {
  lucide.message_circle(size)
}

pub fn menu(size: Int) -> Element(msg) {
  lucide.menu(size)
}

pub fn store(size: Int) -> Element(msg) {
  lucide.store(size)
}

pub fn sparkle(size: Int) -> Element(msg) {
  lucide.sparkles(size)
}
