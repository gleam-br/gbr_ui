//// GBR: UI App Framework.

import gbr/ui/app/router

/// Modelo de dados de um app.
pub opaque type Model(layout, content) {
  Model(router: router.Model(layout, content))
}
