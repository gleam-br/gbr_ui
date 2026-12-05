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
  PageNotFound
  PageLogin(login: content)
  PageHome(main: content)
  PageCustom(layout: layout, main: content)
}
