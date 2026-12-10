//// 🚹 GBR: UI a11y module

import gbr/ui/lustre

/// Estado de carregamento.
pub fn aria_busy(is_loading: Bool) {
  case is_loading {
    True -> lustre.Attribute("aria-busy", "true")
    False -> lustre.Attribute("aria-busy", "false")
  }
}

/// Descrever elementos visuais (ex: imagens) em leitores de tela.
pub fn aria_label(label: String) {
  lustre.Attribute("aria-label", label)
}

/// Descrever elementos usando ref. a outro elemento, exemplo `<h2 id="..." />`.
pub fn aria_labelledby(id: String) {
  lustre.Attribute("aria-labelledby", id)
}

/// Descrever elementos usando ref. a outro elemento, exemplo `<h2 id="..." />`.
pub fn aria_describedby(id: String) {
  lustre.Attribute("aria-describedby", id)
}

/// Ocultar elementos visuais (ex: ícones decorativos) de leitores de tela
pub fn aria_hidden(hidden) {
  case hidden {
    True -> "true"
    False -> "false"
  }
  |> lustre.Attribute("aria-hidden", _)
}

/// Indica se o componente está expandido ou não, útil para sidebar menu.
pub fn aria_modal(modal: Bool) {
  case modal {
    True -> "true"
    False -> "false"
  }
  |> lustre.Attribute("aria-modal", _)
}

/// Indica se o componente está expandido ou não, útil para sidebar menu.
pub fn aria_expanded(expand: Bool) {
  case expand {
    True -> "true"
    False -> "false"
  }
  |> lustre.Attribute("aria-expanded", _)
}

/// Ocultar elementos visualmente na tela mas mantêm para tecnologias assistivas
pub fn sr_only(sr_only) {
  lustre.Classes([#("sr-only", sr_only), #("not-sr-only", !sr_only)])
}
