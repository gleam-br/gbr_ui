//// GBR: UI Web Framework API

import gbr/ui/web/context
import gbr/ui/web/router

pub opaque type Model(layout, content, security) {
  Model(context: context.Context, page: router.Model(layout, content, security))
}

/// Cria novo modelo de dados web a partir do contexto de da página inicial.
pub fn new(context, page) {
  Model(context:, page:)
}

/// Retorna o contexto web.
pub fn context(model) {
  let Model(context:, ..) = model
  context
}

/// Retorna a página web corrente.
pub fn page(model) {
  let Model(page:, ..) = model
  page
}
