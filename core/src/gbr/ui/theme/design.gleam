//// UITheme variant helpers

import gbr/ui/theme

pub fn primary() -> theme.UIVariant {
  theme.VariantPrimary
}

pub fn secondary() -> theme.UIVariant {
  theme.VariantSecondary
}

pub fn tertiary() -> theme.UIVariant {
  theme.VariantTertiary
}

pub fn info() -> theme.UIVariant {
  theme.VariantInfo
}

pub fn success() -> theme.UIVariant {
  theme.VariantSuccess
}

pub fn warning() -> theme.UIVariant {
  theme.VariantWarning
}

pub fn error() -> theme.UIVariant {
  theme.VariantError
}

pub fn filled() -> theme.UIAppearance {
  theme.AppearanceFilled
}

pub fn ghost() -> theme.UIAppearance {
  theme.AppearanceGhost
}

pub fn light() -> theme.UIAppearance {
  theme.AppearanceLight
}

pub fn idle() -> theme.UIState {
  theme.StateIdle
}

pub fn disabled() -> theme.UIState {
  theme.StateDisabled
}

pub fn pressed() -> theme.UIState {
  theme.StatePressed
}

pub fn loading() -> theme.UIState {
  theme.StateLoading
}

pub fn is_primary(variant) -> Bool {
  theme.VariantPrimary == variant
}

pub fn not_primary(variant) -> Bool {
  !is_primary(variant)
}

pub fn variant_to_tokens(to_tokens) {
  fn(variant, _appearance, _stage) { to_tokens(variant) }
}

pub fn appearance_to_tokens(to_tokens) {
  fn(_variant, appearance, _s) { to_tokens(appearance) }
}

pub fn state_to_tokens(to_tokens) {
  fn(_variant, _appearance, state) { to_tokens(state) }
}

pub fn variant_appearance_to_tokens(to_tokens) {
  fn(variant, appearance, _state) { to_tokens(variant, appearance) }
}

pub fn variant_state_to_tokens(to_tokens) {
  fn(variant, _appearance, state) { to_tokens(variant, state) }
}

pub fn appearance_state_to_tokens(to_tokens) {
  fn(_variant, appearance, state) { to_tokens(appearance, state) }
}
