//// GBR: UI Site i18n — Rotulos parametrizaveis zero-hardcoded.
////
//// Permite reutilizar `gbr_ui_site` em qualquer idioma sem strings fixas
//// acopladas a biblioteca.

/// Conjunto de rotulos de acessibilidade e micro-copy dos componentes de site.
pub type SiteLabels {
  SiteLabels(
    site_nav_aria: String,
    mobile_menu_aria: String,
    open_menu_aria: String,
    close_menu_aria: String,
    skip_to_content: String,
    theme_light_aria: String,
    theme_dark_aria: String,
    comparison_feature_col: String,
    faq_list_aria: String,
    included_sr: String,
    excluded_sr: String,
    legal_nav_aria: String,
  )
}

/// Preset em Portugues do Brasil (`pt-BR`).
pub fn pt_br() -> SiteLabels {
  SiteLabels(
    site_nav_aria: "Navegacao principal do site",
    mobile_menu_aria: "Menu mobile",
    open_menu_aria: "Abrir menu",
    close_menu_aria: "Fechar menu",
    skip_to_content: "Pular para o conteudo principal",
    theme_light_aria: "Ativar modo claro",
    theme_dark_aria: "Ativar modo escuro",
    comparison_feature_col: "Recurso",
    faq_list_aria: "Perguntas frequentes",
    included_sr: "Incluido",
    excluded_sr: "Nao incluido",
    legal_nav_aria: "Documentos legais",
  )
}

/// Preset em Ingles (`en-US`).
pub fn en_us() -> SiteLabels {
  SiteLabels(
    site_nav_aria: "Primary site navigation",
    mobile_menu_aria: "Mobile menu",
    open_menu_aria: "Open menu",
    close_menu_aria: "Close menu",
    skip_to_content: "Skip to main content",
    theme_light_aria: "Enable light mode",
    theme_dark_aria: "Enable dark mode",
    comparison_feature_col: "Feature",
    faq_list_aria: "Frequently asked questions",
    included_sr: "Included",
    excluded_sr: "Not included",
    legal_nav_aria: "Legal documents",
  )
}
