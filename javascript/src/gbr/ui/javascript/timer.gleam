//// Fila limitada de timers, com limpeza de `TimerID`.

import gleam/int
import gleam/list

import gbr/ui/javascript

/// Limite máximo de notificações simultâneas exibidas na fila.
pub const default_max_items = 5

/// Prefixo determinístico dos identificadores de temporizador de cada `Toast`.
pub const default_timer_prefix = "gbr_javascript:timer"

/// Notificação temporária vinculada a um identificador e `timer_id` único.
pub opaque type Timer(timer) {
  Timer(identifier: Int, timer_id: String, timer: timer)
}

/// Fila opaca imutável de notificações `Toast` (máximo de 5 itens).
pub opaque type Model(timer) {
  Model(
    max: Int,
    prefix: String,
    next_identifier: Int,
    items: List(Timer(timer)),
  )
}

/// Cria uma nova fila vazia de notificações `Toast`.
pub fn new() -> Model(timer) {
  Model(
    max: default_max_items,
    prefix: default_timer_prefix,
    next_identifier: 1,
    items: [],
  )
}

/// Constrói o `timer_id` determinístico para um identificador numérico.
pub fn timer_id_for(model, identifier) -> String {
  let Model(prefix:, ..) = model

  prefix <> int.to_string(identifier)
}

/// Retorna a lista ordenada de itens ativos (do mais recente ao mais antigo).
pub fn to_list(model: Model(timer)) -> List(Timer(timer)) {
  let Model(items:, ..) = model
  items
}

/// Retorna a quantidade de itens ativos na fila.
pub fn length(model: Model(timer)) -> Int {
  let Model(items:, ..) = model
  list.length(items)
}

/// Informa se não há itens ativos na fila.
pub fn is_empty(model: Model(timer)) -> Bool {
  let Model(items:, ..) = model
  list.is_empty(items)
}

/// Insere um novo `Toast` no topo e cancela timers excedentes acima de 5 itens.
pub fn push(
  model: Model(timer),
  timer: timer,
) -> #(Model(timer), Timer(timer)) {
  let Model(max:, items:, next_identifier:, ..) = model

  let identifier = next_identifier
  let next_identifier = identifier + 1
  let timer_id = timer_id_for(model, identifier)
  let timer = Timer(identifier:, timer_id:, timer:)
  let items = [timer, ..items] |> list.take(max)
  let Nil =
    items
    |> list.drop(max)
    |> list.map(fn(evicted) { evicted.timer_id })
    |> list.each(javascript.clear_timeout)

  #(Model(..model, next_identifier:, items:), timer)
}

/// Remove o `Toast` com `identifier` e cancela imediatamente seu `timer_id`.
pub fn clear(model: Model(timer), identifier: Int) -> Model(timer) {
  let Model(items:, ..) = model

  let #(removed_items, items) =
    list.partition(items, fn(item) { item.identifier == identifier })
  let Nil =
    removed_items
    |> list.map(fn(removed) { removed.timer_id })
    |> list.each(javascript.clear_timeout)

  Model(..model, items:)
}

/// Cancela os timers de todos os `Toast`s ativos e esvazia a fila.
pub fn clear_all(model: Model(timer)) -> Model(timer) {
  let Model(items:, ..) = model

  let Nil =
    items
    |> list.map(fn(item) { item.timer_id })
    |> list.each(javascript.clear_timeout)

  Model(..model, items: [])
}
