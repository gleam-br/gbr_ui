//// GBR: UI App Shell — Estado TEA puro e componivel de apresentacao.
////
//// Embutivel como um unico campo `shell: shell.Model(notice, overlay)` em
//// qualquer app Lustre (PDV, Admin, ERP, Blog, Mobile/Tauri) sem sequestrar
//// o `Model` nem o loop TEA do aplicativo.

import gleam/option.{type Option, None, Some}

import gbr/ui/app/darkmode

/// Estado puro de apresentacao do shell (tema claro/escuro, aviso, overlay,
/// gaveta).
pub opaque type Model(notice, overlay) {
  Model(
    darkmode: darkmode.Model,
    system_dark: Bool,
    notice: Option(notice),
    overlay: Option(overlay),
    drawer_open: Bool,
  )
}

/// Cria estado inicial do shell seguindo a preferencia do sistema operacional.
pub fn new() -> Model(notice, overlay) {
  Model(
    darkmode: darkmode.new(),
    system_dark: False,
    notice: None,
    overlay: None,
    drawer_open: False,
  )
}

/// Indica se o modo escuro esta efetivamente ativo.
pub fn is_dark(model: Model(notice, overlay)) -> Bool {
  darkmode.is_dark(model.darkmode, model.system_dark)
}

/// Retorna o modelo de preferencia de darkmode.
pub fn darkmode(model: Model(notice, overlay)) -> darkmode.Model {
  model.darkmode
}

/// Retorna o estado atual do `prefers-color-scheme` do sistema.
pub fn system_dark(model: Model(notice, overlay)) -> Bool {
  model.system_dark
}

/// Retorna o aviso transiente atual, se houver.
pub fn notice(model: Model(notice, overlay)) -> Option(notice) {
  model.notice
}

/// Retorna o overlay modal ativo, se houver.
pub fn overlay(model: Model(notice, overlay)) -> Option(overlay) {
  model.overlay
}

/// Informa se a gaveta auxiliar (drawer/sidebar) esta aberta.
pub fn drawer_open(model: Model(notice, overlay)) -> Bool {
  model.drawer_open
}

/// Alterna o modo escuro e retorna `#(novo_shell, efetivo_dark)`.
pub fn toggle_darkmode(
  model: Model(notice, overlay),
) -> #(Model(notice, overlay), Bool) {
  let next_dm = darkmode.toggle(model.darkmode, model.system_dark)
  let enabled = darkmode.is_dark(next_dm, model.system_dark)
  #(Model(..model, darkmode: next_dm), enabled)
}

/// Atualiza a preferencia do sistema e retorna `#(novo_shell, efetivo_dark)`.
pub fn set_system_dark(
  model: Model(notice, overlay),
  sys_dark: Bool,
) -> #(Model(notice, overlay), Bool) {
  let enabled = darkmode.is_dark(model.darkmode, sys_dark)
  #(Model(..model, system_dark: sys_dark), enabled)
}

/// Hidrata o estado de darkmode carregado do ambiente local no boot.
pub fn hydrate_darkmode(
  model: Model(notice, overlay),
  enabled: Bool,
) -> Model(notice, overlay) {
  Model(..model, darkmode: darkmode.from_bool(enabled), system_dark: enabled)
}

/// Define ou limpa o aviso atual do shell.
pub fn with_notice(
  model: Model(notice, overlay),
  note: Option(notice),
) -> Model(notice, overlay) {
  Model(..model, notice: note)
}

/// Define um aviso concreto no shell.
pub fn set_notice(
  model: Model(notice, overlay),
  note: notice,
) -> Model(notice, overlay) {
  Model(..model, notice: Some(note))
}

/// Limpa o aviso atual do shell.
pub fn dismiss_notice(model: Model(notice, overlay)) -> Model(notice, overlay) {
  Model(..model, notice: None)
}

/// Abre um overlay exclusivo no shell.
pub fn open_overlay(
  model: Model(notice, overlay),
  ov: overlay,
) -> Model(notice, overlay) {
  Model(..model, overlay: Some(ov))
}

/// Fecha qualquer overlay aberto no shell.
pub fn close_overlay(model: Model(notice, overlay)) -> Model(notice, overlay) {
  Model(..model, overlay: None)
}

/// Define o estado aberto/fechado da gaveta auxiliar.
pub fn with_drawer(
  model: Model(notice, overlay),
  open: Bool,
) -> Model(notice, overlay) {
  Model(..model, drawer_open: open)
}

/// Alterna o estado da gaveta auxiliar.
pub fn toggle_drawer(model: Model(notice, overlay)) -> Model(notice, overlay) {
  Model(..model, drawer_open: !model.drawer_open)
}
