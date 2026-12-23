/**
 * Safe Storybook mount bridge for Lustre v5.7+ with darkmode sync.
 *
 * - Supports immediate mount when container is already connected.
 * - Falls back to MutationObserver with guaranteed disconnect.
 * - Reports mount failures cleanly via onError (zero runtime panic).
 */
export function do_render(coreMountFn) {
  return function render(args, context, gleamViewFn) {
    const container = document.createElement("div");
    container.id = context.id;
    const selector = `#${container.id}`;

    const theme = context?.globals?.theme;
    if (theme === "dark") {
      container.classList.add("dark");
    } else if (theme === "light") {
      container.classList.remove("dark");
    }

    const onAction = (msg) => {
      if (typeof args?.onAction === "function") {
        args.onAction(msg);
      }
    };

    const onError = (reason) => {
      container.setAttribute("data-gbr-storybook-error", "true");
      container.textContent = `Storybook mount error: ${reason}`;
    };

    const invokeMount = () => {
      coreMountFn(selector, args, gleamViewFn, onAction, onError);
    };

    if (container.isConnected) {
      invokeMount();
      return container;
    }

    const observer = new MutationObserver(() => {
      if (container.isConnected || container.parentNode) {
        observer.disconnect();
        invokeMount();
      }
    });

    if (context?.canvasElement) {
      observer.observe(context.canvasElement, {
        childList: true,
        subtree: true,
      });
    } else {
      queueMicrotask(invokeMount);
    }

    return container;
  };
}
