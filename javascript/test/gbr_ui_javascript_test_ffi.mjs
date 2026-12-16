import { unwrap } from "../gleam_stdlib/gleam/option.mjs";

function saveDescriptors(keys) {
  const saved = new Map();
  for (const key of keys) {
    saved.set(key, Object.getOwnPropertyDescriptor(globalThis, key));
  }
  return saved;
}

function restoreDescriptors(saved) {
  for (const [key, desc] of saved.entries()) {
    if (desc === undefined) {
      delete globalThis[key];
    } else {
      Object.defineProperty(globalThis, key, desc);
    }
  }
}

function setGlobal(key, value) {
  if (value === undefined) {
    delete globalThis[key];
    return;
  }
  Object.defineProperty(globalThis, key, {
    value,
    configurable: true,
    writable: true,
  });
}

async function withGlobals(overrides, fn) {
  const keys = Object.keys(overrides);
  const saved = saveDescriptors(keys);
  for (const key of keys) {
    setGlobal(key, overrides[key]);
  }
  try {
    return await fn();
  } finally {
    restoreDescriptors(saved);
  }
}

export function newRef(initial) {
  return { value: initial };
}

export function getRef(ref) {
  return ref.value;
}

export function setRef(ref, value) {
  ref.value = value;
}

export function withEnv(key, valueOpt, fn) {
  const prev = Object.prototype.hasOwnProperty.call(process.env, key)
    ? process.env[key]
    : undefined;
  const next = unwrap(valueOpt, undefined);
  if (next === undefined) {
    delete process.env[key];
  } else {
    process.env[key] = next;
  }
  try {
    return fn();
  } finally {
    if (prev === undefined) {
      delete process.env[key];
    } else {
      process.env[key] = prev;
    }
  }
}

export function delayEffect(ms, value) {
  return new Promise((resolve) => {
    globalThis.setTimeout(() => resolve(value), ms);
  });
}

export function withWindowPrint(shouldThrow, fn) {
  let printed = 0;
  const win = {
    print: () => {
      if (shouldThrow) {
        throw new Error("print failed");
      }
      printed += 1;
    },
  };
  return withGlobals({ window: win }, () => fn(() => printed));
}

export function withNavigatorOnline(onlineOpt, fn) {
  const val = unwrap(onlineOpt, undefined);
  const navigator = val === undefined ? undefined : { onLine: val };
  return withGlobals({ navigator }, fn);
}

export function withWindowEvents(hasWindow, fn) {
  const listeners = {};
  const win = hasWindow
    ? {
        addEventListener: (name, handler) => {
          listeners[name] = listeners[name] || [];
          listeners[name].push(handler);
        },
      }
    : undefined;
  const dispatch = (name, event) => {
    for (const h of listeners[name] || []) {
      h(event);
    }
  };
  return withGlobals({ window: win }, () => fn(dispatch));
}

export function makeEventTarget() {
  const listeners = {};
  return {
    addEventListener: (name, handler) => {
      listeners[name] = listeners[name] || [];
      listeners[name].push(handler);
    },
    dispatch: (name, event) => {
      for (const h of listeners[name] || []) {
        h(event);
      }
    },
  };
}

export function dispatchTargetEvent(target, name, event) {
  target.dispatch(name, event);
}

export function withNavigatorShare(shouldReject, fn) {
  const shared = [];
  const navigator = {
    share: async (payload) => {
      if (shouldReject) {
        throw new Error("share rejected");
      }
      shared.push(payload);
    },
  };
  const lastTitle = () => (shared.length ? shared[0].title : "");
  const lastText = () => (shared.length ? shared[0].text : "");
  return withGlobals({ navigator }, () => fn(lastTitle, lastText));
}

export function withNavigatorClipboard(shouldReject, fn) {
  const written = [];
  const navigator = {
    clipboard: {
      writeText: async (text) => {
        if (shouldReject) {
          throw new Error("clipboard denied");
        }
        written.push(text);
      },
    },
  };
  const lastWritten = () => (written.length ? written[0] : "");
  return withGlobals({ navigator }, () => fn(lastWritten));
}

export function withLocationMock(origin, href, fn) {
  const redirected = [];
  const pushed = [];
  const location = {
    origin,
    _href: href,
    get href() {
      return this._href;
    },
    set href(val) {
      this._href = val;
      redirected.push(val);
    },
  };
  const history = {
    pushState: (_state, _title, url) => {
      pushed.push(url);
    },
  };
  const win = origin || href ? { location } : undefined;
  const getRedirected = () => (redirected.length ? redirected[0] : "");
  const getPushed = () => (pushed.length ? pushed[0] : "");
  return withGlobals(
    { window: win, location, history },
    () => fn(getRedirected, getPushed),
  );
}

export function withDarkmodeMock(matches, initialClasses, fn) {
  const classes = new Set(initialClasses ? initialClasses.split(",").filter(Boolean) : []);
  let changeHandler = null;
  let currentMatches = matches;

  const mediaQuery = {
    get matches() {
      return currentMatches;
    },
    addEventListener: (name, handler) => {
      if (name === "change") {
        changeHandler = handler;
      }
    },
  };

  const element = {
    classList: {
      add: (cls) => classes.add(cls),
      remove: (cls) => classes.delete(cls),
      toggle: (cls, force) => {
        if (force === undefined) {
          if (classes.has(cls)) {
            classes.delete(cls);
            return false;
          }
          classes.add(cls);
          return true;
        }
        if (force) {
          classes.add(cls);
          return true;
        }
        classes.delete(cls);
        return false;
      },
    },
  };

  const win = {
    matchMedia: () => mediaQuery,
  };
  const doc = {
    querySelector: (sel) => (sel === "html" ? element : null),
  };

  const hasClass = (cls) => classes.has(cls);
  const triggerChange = (nextMatches) => {
    currentMatches = nextMatches;
    if (changeHandler) {
      changeHandler();
    }
  };

  return withGlobals(
    { window: win, document: doc },
    () => fn(hasClass, triggerChange),
  );
}

export function withDarkmodeUnavailable(fn) {
  return withGlobals({ window: undefined, document: undefined }, fn);
}

export function withWebStorage(kind, failOnSet, fn) {
  if (kind === "none") {
    return withGlobals(
      { Storage: undefined, localStorage: undefined, sessionStorage: undefined },
      fn,
    );
  }

  class MockStorage {
    constructor() {
      this._data = new Map();
    }
    get length() {
      return this._data.size;
    }
    key(index) {
      const keys = Array.from(this._data.keys());
      return index >= 0 && index < keys.length ? keys[index] : null;
    }
    getItem(key) {
      return this._data.has(key) ? this._data.get(key) : null;
    }
    setItem(key, value) {
      if (failOnSet) {
        throw new Error("QuotaExceededError");
      }
      this._data.set(String(key), String(value));
    }
    removeItem(key) {
      this._data.delete(String(key));
    }
    clear() {
      this._data.clear();
    }
  }

  const instance = new MockStorage();
  const overrides = { Storage: MockStorage };
  overrides[kind] = instance;
  return withGlobals(overrides, fn);
}

export function withStorageManager(available, shouldFail, fn) {
  if (!available) {
    return withGlobals({ StorageManager: undefined, navigator: undefined }, fn);
  }

  class MockStorageManager {
    async estimate() {
      if (shouldFail) throw new Error("estimate failed");
      return { quota: 1024, usage: 256 };
    }
    async getDirectory() {
      if (!(this instanceof MockStorageManager)) {
        throw new TypeError("Illegal invocation");
      }
      if (shouldFail) throw new Error("directory failed");
      return { name: "root" };
    }
    async persist() {
      if (!(this instanceof MockStorageManager)) {
        throw new TypeError("Illegal invocation");
      }
      if (shouldFail) throw new Error("persist failed");
      return true;
    }
    async persisted() {
      if (!(this instanceof MockStorageManager)) {
        throw new TypeError("Illegal invocation");
      }
      if (shouldFail) throw new Error("persisted failed");
      return false;
    }
  }

  const manager = new MockStorageManager();
  return withGlobals(
    { StorageManager: MockStorageManager, navigator: { storage: manager } },
    fn,
  );
}

export function withFileDownloadMock(hasDocument, fn) {
  if (!hasDocument) {
    return withGlobals({ document: undefined }, fn);
  }

  const state = {
    mimeType: "",
    filename: "",
    clicked: false,
    removed: false,
    revoked: false,
  };

  class MockBlob {
    constructor(parts, opts) {
      this.parts = parts;
      this.type = opts?.type;
    }
  }

  const anchor = {
    style: {},
    href: "",
    download: "",
    rel: "",
    click: () => {
      state.clicked = true;
      state.filename = anchor.download;
    },
  };

  const doc = {
    createElement: () => anchor,
    body: {
      appendChild: () => {},
      removeChild: () => {
        state.removed = true;
      },
    },
  };

  const urlApi = {
    createObjectURL: (blob) => {
      state.mimeType = blob.type;
      return "blob:mock-url";
    },
    revokeObjectURL: () => {
      state.revoked = true;
    },
  };

  const getMime = () => state.mimeType;
  const getFilename = () => state.filename;
  const getClicked = () => state.clicked;

  return withGlobals(
    { document: doc, URL: urlApi, Blob: MockBlob },
    () => fn(getMime, getFilename, getClicked),
  );
}
