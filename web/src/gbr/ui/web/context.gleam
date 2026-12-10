//// GBR: UI Web Framework Context inicial.
//// Ambiente operacional de execução da aplicação administrativa.

pub type Mode {
  Testing
  Production
  Development
  Custom(String)
}

pub opaque type Context{
  Context(

  )
}
