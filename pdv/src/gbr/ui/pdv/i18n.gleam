//// GBR: UI PDV i18n — Rotulos parametrizaveis zero-hardcoded.
////
//// Permite reutilizar `gbr_ui_pdv` em qualquer idioma sem strings fixas
//// acopladas a biblioteca.

/// Conjunto de rotulos de acessibilidade e micro-copy dos componentes PDV.
pub type PdvLabels {
  PdvLabels(
    main_nav_aria: String,
    desktop_tabs_aria: String,
    categories_aria: String,
    clear_search_aria: String,
    decrement_prefix: String,
    increment_prefix: String,
    unit_price_suffix: String,
    sale_completed: String,
    sale_voided: String,
    out_of_stock: String,
    low_stock: String,
  )
}

/// Preset em Portugues do Brasil (`pt-BR`).
pub fn pt_br() -> PdvLabels {
  PdvLabels(
    main_nav_aria: "Navegacao principal",
    desktop_tabs_aria: "Abas principais",
    categories_aria: "Categorias",
    clear_search_aria: "Limpar busca",
    decrement_prefix: "Diminuir",
    increment_prefix: "Aumentar",
    unit_price_suffix: " un",
    sale_completed: "Concluida",
    sale_voided: "Estornada",
    out_of_stock: "Esgotado",
    low_stock: "Baixo",
  )
}

/// Preset em Ingles (`en-US`).
pub fn en_us() -> PdvLabels {
  PdvLabels(
    main_nav_aria: "Main navigation",
    desktop_tabs_aria: "Main tabs",
    categories_aria: "Categories",
    clear_search_aria: "Clear search",
    decrement_prefix: "Decrease",
    increment_prefix: "Increase",
    unit_price_suffix: " ea",
    sale_completed: "Completed",
    sale_voided: "Voided",
    out_of_stock: "Out of stock",
    low_stock: "Low stock",
  )
}
