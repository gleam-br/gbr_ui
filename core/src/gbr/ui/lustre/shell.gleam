//// GBR: UI Shell layout.

import gbr/ui/lustre
import gbr/ui/lustre/token/display
import gbr/ui/theme

pub fn application(header, sidebar, a, e) {
  screen(a, [header, sidebar, ..e])
}

pub fn screen(a, e) {
  with_screen() |> lustre.div(a, e)
}

// --- Internal

fn with_screen() {
  theme.new()
  |> theme.with_base_to_tokens(fn() {
    [display.flex_token(), lustre.Class("flex-col h-screen overflow-hidden")]
  })
}
