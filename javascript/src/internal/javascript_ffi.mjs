//// GBR: UI Javascript FFI (timers nomeados e event listeners)

import { Result$Ok, Result$Error } from "../gleam.mjs";

const cacheTimerID = {};

export function winListen(name, handler) {
  try {
    globalThis.window.addEventListener(name, handler);
    return Result$Ok(undefined);
  } catch (error) {
    const msg = error && error.message ? error.message : String(error);
    return Result$Error("Error windown add event listener : " + msg);
  }
}

export function addEventListener(element, name, handler) {
  element.addEventListener(name, handler);
}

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
