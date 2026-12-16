import gbr/ui/javascript/url_search_params as usp
import gleeunit/should

type Ref(a)

@external(javascript, "../../../gbr_ui_javascript_test_ffi.mjs", "newRef")
fn new_ref(initial: a) -> Ref(a)

@external(javascript, "../../../gbr_ui_javascript_test_ffi.mjs", "getRef")
fn get_ref(ref: Ref(a)) -> a

@external(javascript, "../../../gbr_ui_javascript_test_ffi.mjs", "setRef")
fn set_ref(ref: Ref(a), value: a) -> Nil

pub fn new_and_size_test() {
  let empty = usp.new("")
  usp.size(empty) |> should.equal(0)

  let params = usp.new("?a=1&b=2&a=3")
  usp.size(params) |> should.equal(3)
}

pub fn from_list_test() {
  let params =
    usp.from_list([#("nome", "Ana Silva"), #("tag", "a"), #("tag", "b")])

  usp.size(params) |> should.equal(3)
  usp.get(params, "nome") |> should.equal(Ok("Ana Silva"))
  usp.get_all(params, "tag") |> should.equal(["a", "b"])
}

pub fn get_and_get_all_test() {
  let params = usp.new("?a=1&vazio=&a=2")

  usp.get(params, "a") |> should.equal(Ok("1"))
  usp.get(params, "vazio") |> should.equal(Ok(""))
  usp.get(params, "ausente") |> should.equal(Error(Nil))

  usp.get_all(params, "a") |> should.equal(["1", "2"])
  usp.get_all(params, "ausente") |> should.equal([])
}

pub fn has_and_has_value_test() {
  let params = usp.new("a=1&a=2&vazio=")

  usp.has(params, "a") |> should.be_true
  usp.has(params, "vazio") |> should.be_true
  usp.has(params, "x") |> should.be_false

  usp.has_value(params, "a", "1") |> should.be_true
  usp.has_value(params, "a", "2") |> should.be_true
  usp.has_value(params, "a", "3") |> should.be_false
  usp.has_value(params, "vazio", "") |> should.be_true
}

pub fn append_and_immutability_test() {
  let base = usp.new("a=1")
  let updated = usp.append(base, "a", "2")

  usp.get_all(base, "a") |> should.equal(["1"])
  usp.get_all(updated, "a") |> should.equal(["1", "2"])
}

pub fn set_and_immutability_test() {
  let base = usp.new("a=1&a=2&b=3")
  let updated = usp.set(base, "a", "9")

  usp.get_all(base, "a") |> should.equal(["1", "2"])
  usp.get_all(updated, "a") |> should.equal(["9"])
  usp.get(updated, "b") |> should.equal(Ok("3"))
}

pub fn delete_and_delete_value_test() {
  let base = usp.new("a=1&a=2&b=3")

  let without_a1 = usp.delete_value(base, "a", "1")
  usp.get_all(base, "a") |> should.equal(["1", "2"])
  usp.get_all(without_a1, "a") |> should.equal(["2"])

  let without_a = usp.delete(base, "a")
  usp.has(without_a, "a") |> should.be_false
  usp.get(without_a, "b") |> should.equal(Ok("3"))
}

pub fn sort_and_to_string_test() {
  let base = usp.new("c=3&a=2&b=1&a=1")
  let sorted = usp.sort(base)

  usp.to_string(base) |> should.equal("c=3&a=2&b=1&a=1")
  usp.to_string(sorted) |> should.equal("a=2&a=1&b=1&c=3")
}

pub fn keys_values_and_entries_test() {
  let params = usp.new("x=10&y=20&x=30")

  usp.keys(params) |> should.equal(["x", "y", "x"])
  usp.values(params) |> should.equal(["10", "20", "30"])
  usp.entries(params)
  |> should.equal([#("x", "10"), #("y", "20"), #("x", "30")])
}

pub fn for_each_test() {
  let params = usp.new("k1=v1&k2=v2")
  let acc = new_ref([])

  usp.for_each(params, fn(key, value) {
    set_ref(acc, [#(key, value), ..get_ref(acc)])
  })

  get_ref(acc) |> should.equal([#("k2", "v2"), #("k1", "v1")])
}
