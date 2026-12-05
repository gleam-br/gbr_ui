//// GBR: UI Application.

pub type Mode {
  Development
  Production
  Staging
  Custom(String)
}

pub opaque type Model {
  Model(model: Mode)
}

pub opaque type Page(layout, content) {
  PageLogin
  PageHome(main: content)
  PageNotFound
  PageCustom(layout: layout, main: content)
}
