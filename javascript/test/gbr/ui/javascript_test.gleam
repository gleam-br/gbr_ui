//// Testes unitários para todas as funções públicas de `gbr/ui/javascript`.

import gleam/option.{type Option, None, Some}
import gleam/uri

import gbr/ui/javascript.{type Effect}
import gbr/ui/javascript/timer

type Ref(a)

type EventTarget

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "newRef")
fn new_ref(initial: a) -> Ref(a)

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "getRef")
fn get_ref(ref: Ref(a)) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "setRef")
fn set_ref(ref: Ref(a), value: a) -> Nil

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withEnv")
fn with_env(key: String, value: Option(String), run: fn() -> a) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "delayEffect")
fn delay_effect(ms: Int, value: a) -> Effect(a)

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withWindowPrint")
fn with_window_print(should_throw: Bool, run: fn(fn() -> Int) -> a) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withNavigatorOnline")
fn with_navigator_online(online: Option(Bool), run: fn() -> a) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withWindowEvents")
fn with_window_events(
  has_window: Bool,
  run: fn(fn(String, String) -> Nil) -> a,
) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "makeEventTarget")
fn make_event_target() -> EventTarget

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "dispatchTargetEvent")
fn dispatch_target_event(
  target: EventTarget,
  name: String,
  event: String,
) -> Nil

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withNavigatorShare")
fn with_navigator_share(
  should_reject: Bool,
  run: fn(fn() -> String, fn() -> String) -> Effect(a),
) -> Effect(a)

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withNavigatorClipboard")
fn with_navigator_clipboard(
  should_reject: Bool,
  run: fn(fn() -> String) -> Effect(a),
) -> Effect(a)

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withLocationMock")
fn with_location_mock(
  origin: String,
  href: String,
  run: fn(fn() -> String, fn() -> String) -> a,
) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withDarkmodeMock")
fn with_darkmode_mock(
  matches: Bool,
  initial_classes: String,
  run: fn(fn(String) -> Bool, fn(Bool) -> Nil) -> a,
) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withDarkmodeUnavailable")
fn with_darkmode_unavailable(run: fn() -> a) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withWebStorage")
fn with_web_storage(kind: String, fail_on_set: Bool, run: fn() -> a) -> a

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withStorageManager")
fn with_storage_manager(
  available: Bool,
  should_fail: Bool,
  run: fn() -> Effect(a),
) -> Effect(a)

@external(javascript, "../../gbr_ui_javascript_test_ffi.mjs", "withFileDownloadMock")
fn with_file_download_mock(
  has_document: Bool,
  run: fn(fn() -> String, fn() -> String, fn() -> Bool) -> a,
) -> a

// --- Testes de Effect --------------------------------------------------------

pub fn effect_resolve_and_map_test() -> Effect(Nil) {
  javascript.effect_resolve(21)
  |> javascript.effect_map(fn(n) { n * 2 })
  |> javascript.effect_map(fn(total) {
    assert total == 42
    Nil
  })
}

pub fn effect_then_test() -> Effect(Nil) {
  javascript.effect_resolve("gbr")
  |> javascript.effect_then(fn(prefix) {
    javascript.effect_resolve(prefix <> "_ui")
  })
  |> javascript.effect_map(fn(result) {
    assert result == "gbr_ui"
    Nil
  })
}

pub fn effect_perform_test() -> Effect(Nil) {
  let called = new_ref("")
  let eff = javascript.effect_resolve("done")
  javascript.effect_perform(eff, fn(val) { set_ref(called, val) })
  delay_effect(10, Nil)
  |> javascript.effect_map(fn(_) {
    assert get_ref(called) == "done"
    Nil
  })
}

// --- Testes de Ambiente e Timers ---------------------------------------------

pub fn env_test() {
  with_env("GBR_TEST_KEY", Some("valor_ok"), fn() {
    assert javascript.env("GBR_TEST_KEY") == Ok("valor_ok")
  })
  with_env("GBR_TEST_KEY", None, fn() {
    assert javascript.env("GBR_TEST_KEY") == Error(Nil)
  })
}

pub fn timers_set_has_clear_test() -> Effect(Nil) {
  let fired = new_ref(0)
  javascript.set_timeout("t1", 15, fn() { set_ref(fired, get_ref(fired) + 1) })
  assert javascript.has_timer("t1") == True
  assert javascript.has_timer("inexistente") == False

  javascript.set_timeout("t2", 15, fn() { set_ref(fired, get_ref(fired) + 10) })
  assert javascript.has_timer("t2") == True
  javascript.clear_timeout("t2")
  assert javascript.has_timer("t2") == False

  delay_effect(35, Nil)
  |> javascript.effect_map(fn(_) {
    assert get_ref(fired) == 1
    assert javascript.has_timer("t1") == False
    Nil
  })
}

// --- Testes de Window, Navigator e Eventos -----------------------------------

pub fn window_print_test() {
  with_window_print(False, fn(get_count) {
    assert javascript.window_print() == Ok(Nil)
    assert get_count() == 1
  })
  with_window_print(True, fn(_) {
    assert case javascript.window_print() {
      Error(_) -> True
      Ok(_) -> False
    }
  })
}

pub fn window_is_online_test() {
  with_navigator_online(Some(True), fn() {
    assert javascript.window_is_online() == Ok(True)
  })
  with_navigator_online(Some(False), fn() {
    assert javascript.window_is_online() == Ok(False)
  })
  with_navigator_online(None, fn() {
    assert case javascript.window_is_online() {
      Error(_) -> True
      Ok(_) -> False
    }
  })
}

pub fn window_add_event_listener_test() {
  with_window_events(True, fn(dispatch) {
    let received = new_ref("")
    let res =
      javascript.window_add_event_listener("resize", fn(ev) {
        set_ref(received, ev)
      })
    assert res == Ok(Nil)
    dispatch("resize", "1024x768")
    assert get_ref(received) == "1024x768"
  })
  with_window_events(False, fn(_) {
    assert case javascript.window_add_event_listener("resize", fn(_) { Nil }) {
      Error(_) -> True
      Ok(_) -> False
    }
  })
}

pub fn add_event_listener_test() {
  let target = make_event_target()
  let received = new_ref("")
  javascript.add_event_listener(target, "click", fn(ev) {
    set_ref(received, ev)
  })
  dispatch_target_event(target, "click", "clicked")
  assert get_ref(received) == "clicked"
}

pub fn navigator_share_success_test() -> Effect(Nil) {
  with_navigator_share(False, fn(get_title, get_text) {
    javascript.navigator_share("Titulo", "Mensagem")
    |> javascript.effect_map(fn(res) {
      assert res == Ok(Nil)
      assert get_title() == "Titulo"
      assert get_text() == "Mensagem"
      Nil
    })
  })
}

pub fn navigator_share_error_test() -> Effect(Nil) {
  with_navigator_share(True, fn(_, _) {
    javascript.navigator_share("Titulo", "Mensagem")
    |> javascript.effect_map(fn(res) {
      assert case res {
        Error(_) -> True
        Ok(_) -> False
      }
      Nil
    })
  })
}

pub fn navigator_clipboard_write_text_success_test() -> Effect(Nil) {
  with_navigator_clipboard(False, fn(get_written) {
    javascript.navigator_clipboard_write_text("copiado")
    |> javascript.effect_map(fn(res) {
      assert res == Ok(Nil)
      assert get_written() == "copiado"
      Nil
    })
  })
}

pub fn navigator_clipboard_write_text_error_test() -> Effect(Nil) {
  with_navigator_clipboard(True, fn(_) {
    javascript.navigator_clipboard_write_text("copiado")
    |> javascript.effect_map(fn(res) {
      assert case res {
        Error(_) -> True
        Ok(_) -> False
      }
      Nil
    })
  })
}

// --- Testes de Location ------------------------------------------------------

pub fn location_test() {
  with_location_mock(
    "https://example.com:8443",
    "https://example.com:8443/app?a=1#sec",
    fn(get_redirected, get_pushed) {
      let assert Ok(origin_uri) = javascript.location_origin()
      assert origin_uri.scheme == Some("https")
      assert origin_uri.host == Some("example.com")
      assert origin_uri.port == Some(8443)

      let assert Ok(href_uri) = javascript.location_href()
      assert href_uri.path == "/app"
      assert href_uri.query == Some("a=1")
      assert href_uri.fragment == Some("sec")
      assert uri.to_string(href_uri) == "https://example.com:8443/app?a=1#sec"

      javascript.location_redirect_to("https://example.com/novo")
      assert get_redirected() == "https://example.com/novo"

      javascript.location_push_state("/rota")
      assert get_pushed() == "/rota"
    },
  )

  with_location_mock("", "", fn(_, _) {
    assert case javascript.location_origin() {
      Error(_) -> True
      Ok(_) -> False
    }
    assert case javascript.location_href() {
      Error(_) -> True
      Ok(_) -> False
    }
  })
}

// --- Testes de Darkmode ------------------------------------------------------

pub fn darkmode_classes_and_media_test() {
  with_darkmode_mock(True, "", fn(has_class, trigger_change) {
    assert javascript.darkmode_match_media("(prefers-color-scheme: dark)")
      == True

    javascript.darkmode_add_class("html", "dark")
    assert has_class("dark") == True

    javascript.darkmode_remove_class("html", "dark")
    assert has_class("dark") == False

    assert javascript.darkmode_toggle_class("html", "dark", None) == True
    assert javascript.darkmode_toggle_class("html", "dark", Some(True)) == True
    assert javascript.darkmode_toggle_class("html", "dark", Some(False))
      == False

    let states = new_ref([])
    javascript.darkmode_on_prefers_dark(fn(is_dark) {
      set_ref(states, [is_dark, ..get_ref(states)])
    })
    trigger_change(False)
    assert get_ref(states) == [False, True]
  })

  with_darkmode_unavailable(fn() {
    assert javascript.darkmode_match_media("(prefers-color-scheme: dark)")
      == False
    javascript.darkmode_add_class("html", "dark")
    javascript.darkmode_remove_class("html", "dark")
    assert javascript.darkmode_toggle_class("html", "dark", Some(False))
      == False
    javascript.darkmode_on_prefers_dark(fn(_) { Nil })
  })
}

// --- Testes de Web Storage ---------------------------------------------------

pub fn web_storage_local_and_session_test() {
  with_web_storage("localStorage", False, fn() {
    let assert Ok(store) = javascript.local_storage()
    assert javascript.storage_length(store) == 0
    assert javascript.storage_set_item(store, "tema", "escuro") == Ok(Nil)
    assert javascript.storage_length(store) == 1
    assert javascript.storage_key(store, 0) == Ok("tema")
    assert javascript.storage_get_item(store, "tema") == Ok("escuro")
    assert javascript.storage_remove_item(store, "tema") == Ok(Nil)
    assert javascript.storage_length(store) == 0
    assert javascript.storage_set_item(store, "k", "v") == Ok(Nil)
    assert javascript.storage_clear(store) == Ok(Nil)
    assert javascript.storage_length(store) == 0
    assert case javascript.storage_get_item(store, "ausente") {
      Error(_) -> True
      Ok(_) -> False
    }
    assert case javascript.storage_key(store, 99) {
      Error(_) -> True
      Ok(_) -> False
    }
  })

  with_web_storage("sessionStorage", True, fn() {
    let assert Ok(store) = javascript.session_storage()
    assert case javascript.storage_set_item(store, "k", "v") {
      Error(_) -> True
      Ok(_) -> False
    }
  })

  with_web_storage("none", False, fn() {
    assert case javascript.local_storage() {
      Error(_) -> True
      Ok(_) -> False
    }
    assert case javascript.session_storage() {
      Error(_) -> True
      Ok(_) -> False
    }
  })
}

// --- Testes de StorageManager ------------------------------------------------

pub fn storage_manager_success_test() -> Effect(Nil) {
  with_storage_manager(True, False, fn() {
    let assert Ok(manager) = javascript.get_storage()
    javascript.storage_estimate(manager)
    |> javascript.effect_then(fn(est) {
      assert est == Ok(#(1024, 256))
      javascript.storage_directory(manager)
    })
    |> javascript.effect_then(fn(dir_res) {
      assert case dir_res {
        Ok(_) -> True
        Error(_) -> False
      }
      javascript.storage_persist(manager)
    })
    |> javascript.effect_then(fn(persist_res) {
      assert persist_res == Ok(True)
      javascript.storage_persisted(manager)
    })
    |> javascript.effect_map(fn(persisted_res) {
      assert persisted_res == Ok(False)
      Nil
    })
  })
}

pub fn storage_manager_error_test() -> Effect(Nil) {
  with_storage_manager(False, False, fn() {
    assert case javascript.get_storage() {
      Error(_) -> True
      Ok(_) -> False
    }
    javascript.effect_resolve(Nil)
  })
  |> javascript.effect_then(fn(_) {
    with_storage_manager(True, True, fn() {
      let assert Ok(manager) = javascript.get_storage()
      javascript.storage_estimate(manager)
      |> javascript.effect_then(fn(est) {
        assert case est {
          Error(_) -> True
          Ok(_) -> False
        }
        javascript.storage_directory(manager)
      })
      |> javascript.effect_then(fn(dir_res) {
        assert case dir_res {
          Error(_) -> True
          Ok(_) -> False
        }
        javascript.storage_persist(manager)
      })
      |> javascript.effect_then(fn(persist_res) {
        assert case persist_res {
          Error(_) -> True
          Ok(_) -> False
        }
        javascript.storage_persisted(manager)
      })
      |> javascript.effect_map(fn(persisted_res) {
        assert case persisted_res {
          Error(_) -> True
          Ok(_) -> False
        }
        Nil
      })
    })
  })
}

// --- Testes de Download de Arquivos ------------------------------------------

pub fn file_save_as_test() {
  with_file_download_mock(True, fn(get_mime, get_filename, get_clicked) {
    assert javascript.file_save_as(<<"abc":utf8>>, "doc.bin") == Ok(Nil)
    assert get_mime() == "application/octet-stream"
    assert get_filename() == "doc.bin"
    assert get_clicked() == True

    assert javascript.file_save_as_mime_type(
        <<"ok":utf8>>,
        "dados.csv",
        "text/csv",
      )
      == Ok(Nil)
    assert get_mime() == "text/csv"
    assert get_filename() == "dados.csv"
  })

  with_file_download_mock(False, fn(_, _, _) {
    assert case javascript.file_save_as(<<"x":utf8>>, "a.txt") {
      Error(_) -> True
      Ok(_) -> False
    }
  })
}

pub fn timer_evicts_oldest_when_exceeding_max_test() {
  let q0 = timer.new()
  let tid1 = timer.timer_id_for(q0, 1)
  let #(q1, _) = timer.push(q0, "a")
  javascript.set_timeout(tid1, 5000, fn() { Nil })
  assert javascript.has_timer(tid1) == True

  let #(q2, _) = timer.push(q1, "b")
  let #(q3, _) = timer.push(q2, "c")
  let #(q4, _) = timer.push(q3, "d")
  let #(q5, _) = timer.push(q4, "e")
  let #(q6, _) = timer.push(q5, "f")

  assert timer.length(q6) == timer.default_max_items
  assert javascript.has_timer(tid1) == False
  let _ = timer.clear_all(q6)
  Nil
}
