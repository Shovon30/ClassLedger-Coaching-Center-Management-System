"use strict";

// Presentation only. No page-specific listeners, custom cursor or changes to record data.
(() => {
  const supported = matchMedia(
    "(any-hover: hover) and (any-pointer: fine) and (prefers-reduced-motion: no-preference) and (forced-colors: none)",
  );
  const toggle = document.getElementById("glass-toggle");
  const preference = "classledger.glass";
  let enabled = true;
  try {
    enabled = localStorage.getItem(preference) !== "off";
  } catch {}

  function part(name, parent) {
    const node = document.createElement("div");
    node.className = "glass-" + name;
    if (parent) parent.append(node);
    return node;
  }
  const layer = part("layer");
  layer.setAttribute("aria-hidden", "true");
  const pane = part("pane", layer);
  const shine = part("shine", pane);
  const drop = part("drop", layer);
  const wave = part("wave", layer);
  const controls = [
    "button:enabled",
    "a:not(.skip)",
    ".global-search",
    "input",
    "select",
    "tbody tr",
    ".hero",
    ".panel",
    ".tabs",
  ].join(",");
  let target = null,
    frame = 0,
    lastFrame = 0,
    lastMove = 0;
  let x = 0,
    y = 0,
    goalX = 0,
    goalY = 0,
    bounds = null;
  let listeners, glide, group, origin, exitTime;

  function clear() {
    cancelAnimationFrame(frame);
    frame = lastFrame = lastMove = 0;
    target = bounds = null;
    glide?.cancel();
    group = origin = null;
    layer.classList.remove("moving");
    pane.classList.remove("lit");
    for (const animation of wave.getAnimations()) animation.cancel();
  }

  // Keep the effect in the same top layer as the hovered control, including modal forms.
  function hostFor(node) {
    const host = node.closest("dialog[open]") || document.body;
    if (host !== layer.parentNode) {
      clear();
      host.append(layer);
    }
  }
  function select(node) {
    const hit = node.closest(".global-search") || node.closest(controls);
    if (hit === target) return;
    // Keep the previous outline briefly across the narrow gaps between adjacent keys.
    if (target && group) {
      origin = pane.getBoundingClientRect();
      exitTime = performance.now();
    }
    target = hit;
    bounds = null;
    if (!target) {
      pane.classList.remove("lit");
      layer.classList.remove("on-control");
      return;
    }
    const linked = target.closest(
      "nav,.tabs,tbody,.quick-actions,#metrics,.flyout",
    );
    if (!linked || linked !== group || performance.now() - exitTime > 140)
      origin = null;
    glide?.cancel();
    group = linked;
    layer.classList.toggle(
      "on-control",
      target.matches("button:not(.metric),input,select,a,.global-search"),
    );
    const row = target.matches("tr");
    const brand = target.matches(".primary, .hero, [aria-current]");
    pane.dataset.tone = brand ? "brand" : row ? "row" : "neutral";
    const radius = getComputedStyle(target).borderTopLeftRadius;
    pane.style.borderRadius = radius === "0px" ? "8px" : radius;
    pane.classList.add("lit");
  }

  // Only sample the current target. Clip wide report rows at the scrolling wrapper.
  function drawPane() {
    if (!target) return;
    if (!target.isConnected) return clear();
    const rect = target.getBoundingClientRect();
    let left = rect.left,
      right = rect.right;
    if (target.matches("tr")) {
      const viewport = target.closest(".scroll");
      if (viewport) {
        const clip = viewport.getBoundingClientRect();
        left = Math.max(left, clip.left);
        right = Math.min(right, clip.right);
      }
    }
    const width = right - left;
    if (origin && width > 0 && rect.height > 0) {
      const tx = origin.left + origin.width / 2 - left - width / 2;
      const ty = origin.top + origin.height / 2 - rect.top - rect.height / 2;
      if (
        Math.abs(tx) < 340 &&
        Math.abs(ty) < 150 &&
        Math.abs(origin.width - width) < 120 &&
        Math.abs(origin.height - rect.height) < 40
      ) {
        // Only the highlight moves between related elements. Actual targets never slide.
        glide = pane.animate(
          [
            {
              translate: tx + "px " + ty + "px",
              scale: origin.width / width + " " + origin.height / rect.height,
            },
            { translate: "0 0", scale: "1 1" },
          ],
          { duration: 230, easing: "cubic-bezier(.18,.76,.22,1)" },
        );
      }
      origin = null;
    }
    if (!bounds || width !== bounds.width || rect.height !== bounds.height) {
      pane.style.width = width + "px";
      pane.style.height = rect.height + "px";
    }
    if (!bounds || left !== bounds.left || rect.top !== bounds.top) {
      pane.style.transform = translate(left, rect.top);
    }
    bounds = { left, top: rect.top, width, height: rect.height };
    shine.style.transform = translate(
      Math.max(0, Math.min(width, x - left)),
      0,
    );
  }
  function translate(left, top) {
    return "translate3d(" + left + "px," + top + "px,0)";
  }

  // Exponential easing is frame-rate independent. The stretch follows the velocity
  // vector without rotating the reflection when the direction reverses.
  function draw(now) {
    frame = 0;
    const elapsed = lastFrame ? Math.min(45, now - lastFrame) : 16;
    lastFrame = now;
    const follow = 1 - Math.exp(-elapsed / 48);
    const dx = goalX - x,
      dy = goalY - y;
    const distance = Math.hypot(dx, dy);
    const amount = Math.min(0.55, distance / 145);
    const ux = distance ? dx / distance : 0,
      uy = distance ? dy / distance : 0;
    const wide = 1 + amount,
      thin = 1 - amount * 0.44;
    const a = thin + (wide - thin) * ux * ux;
    const b = (wide - thin) * ux * uy;
    const d = thin + (wide - thin) * uy * uy;
    x += dx * follow;
    y += dy * follow;
    drawPane();
    if (!lastMove) return;
    drop.style.transform =
      translate(x, y) + " matrix(" + [a, b, b, d, 0, 0].join(",") + ")";
    if (now - lastMove < 270 || distance > 0.3) {
      frame = requestAnimationFrame(draw);
    } else {
      layer.classList.remove("moving");
      lastFrame = 0;
    }
  }

  function move(e) {
    if (e.pointerType !== "mouse" || e.buttons) {
      if (lastMove) clear();
      return;
    }
    hostFor(e.target);
    const now = performance.now();
    goalX = e.clientX;
    goalY = e.clientY;
    // Avoid flying in from a stale position after the user returns to the page.
    if (
      !lastMove ||
      now - lastMove > 650 ||
      Math.hypot(goalX - x, goalY - y) > 300
    ) {
      x = goalX;
      y = goalY;
    }
    select(e.target);
    lastMove = now;
    layer.classList.add("moving");
    if (!frame) frame = requestAnimationFrame(draw);
  }

  function press(e) {
    clear();
    if (
      e.pointerType !== "mouse" ||
      e.button !== 0 ||
      !e.target.closest("button:enabled,a") ||
      e.target.closest("#theme,#profile-theme")
    )
      return;
    hostFor(e.target);
    wave.style.left = e.clientX + "px";
    wave.style.top = e.clientY + "px";
    wave.animate(
      [
        { transform: "scale(.12)", opacity: 0.95 },
        { transform: "scale(.72)", opacity: 0.52, offset: 0.42 },
        { transform: "scale(1.28)", opacity: 0 },
      ],
      { duration: 470, easing: "cubic-bezier(.19,.62,.34,1)" },
    );
  }

  function configure() {
    listeners?.abort();
    clear();
    layer.remove();
    toggle.hidden = !supported.matches;
    toggle.setAttribute("aria-checked", String(enabled));
    if (!supported.matches || !enabled) return;
    listeners = new AbortController();
    const options = { signal: listeners.signal, passive: true, capture: true };
    document.addEventListener("pointermove", move, options);
    document.addEventListener("pointerdown", press, options);
    document.documentElement.addEventListener("pointerleave", clear, {
      signal: listeners.signal,
    });
    for (const event of [
      "scroll",
      "keydown",
      "pointercancel",
      "visibilitychange",
      "close",
    ]) {
      document.addEventListener(event, clear, options);
    }
    window.addEventListener("resize", clear, options);
    window.addEventListener("blur", clear, { signal: listeners.signal });
  }
  toggle.addEventListener("click", () => {
    enabled = !enabled;
    try {
      localStorage.setItem(preference, enabled ? "on" : "off");
    } catch {}
    configure();
  });
  supported.addEventListener("change", configure);
  configure();
})();
