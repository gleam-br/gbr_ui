//// GBR: UI Javascript FFI

import {
  Result$Ok,
  Result$Error,
  toList,
} from "../gleam.mjs";

import {
  Option$Some,
  Option$None,
  unwrap as optionUnwrap,
} from "../../gleam_stdlib/gleam/option.mjs";

import {
  Uri$Uri,
} from "../../gleam_stdlib/gleam/uri.mjs";

// --- Auxiliares internos -----------------------------------------------------

const unwrap = optionUnwrap;
const newOk = Result$Ok;
const newError = Result$Error;
const getError = (error) =>
  error && error.message ? error.message : `${JSON.stringify(error)}`;

function checkNull(value, errorMessage) {
  if (value !== null && value !== undefined) {
    return newOk(value);
  }
  return newError(errorMessage + " : Value is null");
}

function maybe(callback, errorMessage) {
  try {
    return newOk(callback());
  } catch (error) {
    return newError(errorMessage + " : " + getError(error));
  }
}

async function maybeAsync(callback, errorMessage) {
  try {
    return newOk(await callback());
  } catch (error) {
    return newError(errorMessage + " : " + getError(error));
  }
}

function maybeInstanceOf(targetObject, expectedClass, errorMessage) {
  try {
    if (!expectedClass) {
      return newError(errorMessage + " not found");
    }
    if (!(targetObject instanceof expectedClass)) {
      return newError(errorMessage + " invalid storage instance");
    }
    return newOk(targetObject);
  } catch (error) {
    return newError(errorMessage + " instance of: " + getError(error));
  }
}

function gleamUriFromJsUrl(url) {
  return Uri$Uri(
    url.protocol ? Option$Some(url.protocol.slice(0, -1)) : Option$None(),
    Option$None(),
    url.hostname ? Option$Some(url.hostname) : Option$None(),
    url.port ? Option$Some(Number(url.port)) : Option$None(),
    url.pathname,
    url.search ? Option$Some(url.search.slice(1)) : Option$None(),
    url.hash ? Option$Some(url.hash.slice(1)) : Option$None(),
  );
};

// --- Effects (escondendo Promise, etc)

export function effectResolve(value) {
  return Promise.resolve(value);
}

export function effectMap(effect, fun) {
  return effect.then(fun);
}

export function effectThen(effect, fun) {
  return effect.then(fun);
}

export function effectPerform(effect, callback) {
  effect.then(callback);
}

// --- API Window / Navigator

export function windownPrint() {
  return maybe(() => globalThis?.window?.print(), "Error window print");
}

export function windownIsOnline() {
  return maybe(() => {
    if (typeof globalThis?.navigator?.onLine !== "boolean") {
      throw new Error("navigator.onLine not available");
    }
    return globalThis.navigator.onLine;
  }, "Error windown is online");
}

export function windownAddEventListener(name, handler) {
  return maybe(() => window.addEventListener(name, handler),
    "Error windown add event listener");
}


export function navigatorShare(title, message) {
  return maybeAsync(() => globalThis.navigator.share({ title, text: message }),
      "Error in navigator share");
}

export function navigatorCliboardWriteText(text){
  return maybeAsync(() => globalThis?.navigator.clipboard.writeText(text),
      "Error cliboard write text")
}

// API Events

export function addEventListener(element, name, handler) {
  element.addEventListener(name, handler);
}

// --- API Timers (sem vazamento de chaves em cacheTimerID) --------------------

const cacheTimerID = {};

export function setTimeout(timerID, delay, callback) {
  clearTimeout(timerID);
  const timerIDRef = globalThis.setTimeout(() => {
    delete cacheTimerID[timerID];
    callback();
  }, delay);
  cacheTimerID[timerID] = timerIDRef;
}

export function clearTimeout(timerID) {
  if (timerID in cacheTimerID) {
    globalThis.clearTimeout(cacheTimerID[timerID]);
    delete cacheTimerID[timerID];
  }
}

export function hasTimer(timerID) {
  return Object.prototype.hasOwnProperty.call(cacheTimerID, timerID);
}

// --- API Variáveis de Ambiente -----------------------------------------------

export function getEnv(key) {
  if (
    typeof import.meta !== "undefined" &&
    import.meta.env &&
    import.meta.env[key]
  ) {
    return newOk(import.meta.env[key]);
  }
  if (
    typeof process !== "undefined" &&
    process.env &&
    process.env[key]
  ) {
    return newOk(process.env[key]);
  }
  return newError(undefined);
}

// --- API Window Location -----------------------------------------------------

export const locationOrigin = () => {
  return maybe(() => {
    const currentOrigin = globalThis?.window?.location?.origin;
    if (!currentOrigin) {
      throw new Error("object location origin not found!");
    }
    const url = new URL(currentOrigin);
    return gleamUriFromJsUrl(url);
  }, "Error get location origin");
};

export const locationHref = () => {
  return maybe(() => {
    const currentHref = globalThis?.window?.location?.href;
    if (!currentHref) {
      throw new Error("object location href not found!");
    }
    const url = new URL(currentHref);
    return gleamUriFromJsUrl(url);
  }, "Error get location href");
};

export function locationRedirectTo(url) {
  if (globalThis?.location) {
    globalThis.location.href = url;
  }
}

export function locationPushState(url) {
  if (globalThis?.history?.pushState) {
    globalThis.history.pushState({}, "", url);
  }
}

// --- API Darkmode ------------------------------------------------------------

export function darkmodeMatchMedia(selector) {
  if (typeof globalThis?.window?.matchMedia === "function") {
    return Boolean(globalThis.window.matchMedia(selector)?.matches);
  }
  return false;
}

export function darkmodeAddClass(selector, toggleSelector) {
  const element = globalThis?.document?.querySelector?.(selector);
  if (element && element.classList) {
    element.classList.add(toggleSelector);
  }
}

export function darkmodeRemoveClass(selector, toggleSelector) {
  const element = globalThis?.document?.querySelector?.(selector);
  if (element && element.classList) {
    element.classList.remove(toggleSelector);
  }
}

export function darkmodeToggleClass(selector, toggleSelector, force) {
  const forcedValue = unwrap(force, undefined);
  const element = globalThis?.document?.querySelector?.(selector);
  if (element && element.classList) {
    return element.classList.toggle(toggleSelector, forcedValue);
  }
  return forcedValue !== undefined ? Boolean(forcedValue) : true;
}

export function darkmodeOnPrefersDark(callback) {
  const media = globalThis?.window?.matchMedia?.("(prefers-color-scheme: dark)");
  if (!media) {
    return;
  }
  const handler = () => callback(media.matches);
  addEventListener(media, "change", handler);
  handler();
}

// --- API Storage -------------------------------------------------------------

export function getStorage() {
  return maybe(() => {
    const storageManager = globalThis?.navigator?.storage;
    if (globalThis.StorageManager && storageManager instanceof StorageManager) {
      return storageManager;
    }
    throw new Error("No available storage manager!");
  }, "Error get storage");
}

export async function storageEstimate(storageManager) {
  return await maybeAsync(async () => {
    const { quota, usage } = await storageManager.estimate();
    return [quota, usage];
  }, "Error estimate");
}

export async function storageDirectory(storageManager) {
  return await maybeAsync(
    () => storageManager.getDirectory(),
    "Error directory",
  );
}

export async function storagePersist(storageManager) {
  return await maybeAsync(() => storageManager.persist(), "Error persist");
}

export async function storagePersisted(storageManager) {
  return await maybeAsync(
    () => storageManager.persisted(),
    "Error persisted",
  );
}

export function localStorage() {
  try {
    return maybeInstanceOf(
      globalThis.localStorage,
      globalThis.Storage,
      "localStorage",
    );
  } catch (error) {
    return newError("Error localStorage: " + getError(error));
  }
}

export function sessionStorage() {
  try {
    return maybeInstanceOf(
      globalThis.sessionStorage,
      globalThis.Storage,
      "sessionStorage",
    );
  } catch (error) {
    return newError("Error sessionStorage: " + getError(error));
  }
}

export function storageLength(storage) {
  return storage.length;
}

export function storageKey(storage, index) {
  return checkNull(storage.key(index), String(index));
}

export function storageGetItem(storage, keyName) {
  return checkNull(storage.getItem(keyName), keyName);
}

export function storageSetItem(storage, keyName, keyValue) {
  return maybe(
    () => storage.setItem(keyName, keyValue),
    "Error set item key: " + keyName,
  );
}

export function storageRemoveItem(storage, keyName) {
  return maybe(
    () => storage.removeItem(keyName),
    "Error remove item key: " + keyName,
  );
}

export function storageClear(storage) {
  return maybe(() => storage.clear(), "Error clear");
}

// --- Download de Arquivos em SPAs/PWAs ---------------------------------------

export function fileDownloadSaveAs(
  gleamBitArray,
  filename,
  mimeType = "application/octet-stream",
) {
  return maybe(() => {
    const rawData =
      gleamBitArray.buffer instanceof ArrayBuffer
        ? gleamBitArray.buffer
        : gleamBitArray.rawBuffer || new Uint8Array(gleamBitArray);

    const blob = new Blob([rawData], { type: mimeType });
    const url = URL.createObjectURL(blob);

    const anchor = document.createElement("a");
    anchor.style.display = "none";
    anchor.href = url;
    anchor.download = filename;
    anchor.rel = "noopener noreferrer";

    document.body.appendChild(anchor);
    anchor.click();

    globalThis.setTimeout(() => {
      document.body.removeChild(anchor);
      URL.revokeObjectURL(url);
    }, 200);
  }, "Error download file");
}

// --- URLSearchParams (Wrapper imutavel / clone-on-write) ---------------------

export function newUrlSearchParams(query) {
  return new URLSearchParams(query);
}

export function urlSearchParamsFromList(entries) {
  return new URLSearchParams(entries.toArray());
}

export function urlSearchParamsSize(params) {
  return params.size;
}

export function urlSearchParamsInstanceGet(params, key) {
  const value = params.get(key);
  return value !== null ? newOk(value) : newError(undefined);
}

export function urlSearchParamsGetAll(params, key) {
  return toList(params.getAll(key));
}

export function urlSearchParamsHas(params, key) {
  return params.has(key);
}

export function urlSearchParamsHasValue(params, key, value) {
  return params.has(key, value);
}

export function urlSearchParamsAppend(params, key, value) {
  const next = new URLSearchParams(params);
  next.append(key, value);
  return next;
}

export function urlSearchParamsSet(params, key, value) {
  const next = new URLSearchParams(params);
  next.set(key, value);
  return next;
}

export function urlSearchParamsDelete(params, key) {
  const next = new URLSearchParams(params);
  next.delete(key);
  return next;
}

export function urlSearchParamsDeleteValue(params, key, value) {
  const next = new URLSearchParams(params);
  next.delete(key, value);
  return next;
}

export function urlSearchParamsSort(params) {
  const next = new URLSearchParams(params);
  next.sort();
  return next;
}

export function urlSearchParamsKeys(params) {
  return toList(Array.from(params.keys()));
}

export function urlSearchParamsValues(params) {
  return toList(Array.from(params.values()));
}

export function urlSearchParamsEntries(params) {
  return toList(Array.from(params.entries()));
}

export function urlSearchParamsForEach(params, callback) {
  params.forEach((value, key) => callback(key, value));
}

export function urlSearchParamsToString(params) {
  return params.toString();
}
