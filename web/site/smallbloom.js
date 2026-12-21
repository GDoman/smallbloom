(() => {
  "use strict";
  const q = (selector) => document.querySelector(selector);
  const el = (tag, cls, text) => {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  };
  const names = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  const today = 3;
  const storeKey = "mallow-pocket-demo-v1";
  const ideas = [
    {
      id: "water",
      name: "Drink water",
      note: "A glass in the morning",
      color: ["#deeff9", "#377b9e"],
      icon: "M12 2C9 6 6 9 6 13a6 6 0 0 0 12 0c0-4-3-7-6-11Zm-3 11c0 2 1 3 3 3",
    },
    {
      id: "walk",
      name: "Take a walk",
      note: "A few minutes outside",
      color: ["#ffead3", "#9d5a35"],
      icon: "M13 4a1.5 1.5 0 1 0 0 .1M7 21l3-6m4 6-1-5-3-3 2-5 3 4h3m-7-4-4 3-1 4",
    },
    {
      id: "read",
      name: "Read a little",
      note: "Just one page",
      color: ["#e0eee0", "#3b7756"],
      icon: "M3 5c4-1 6 0 9 1 3-1 5-2 9-1v13c-4-1-6 0-9 1-3-1-5-2-9-1zm9 1v13M6 9l2 .5m8 0 2-.5m-12 4 2 .5m8 0 2-.5",
    },
  ];
  const sampleState = () => ({
    custom: [],
    check: { 0: ["water"], 1: ["read"], 2: ["water", "walk"] },
  });
  let state = sampleState(),
    selected = today;
  let storageAvailable = true;
  try {
    const raw = JSON.parse(localStorage.getItem(storeKey) || "null");
    if (
      raw &&
      Array.isArray(raw.custom) &&
      raw.check &&
      typeof raw.check === "object"
    ) {
      const ids = new Set(ideas.map((h) => h.id));
      for (const h of raw.custom.slice(0, 4)) {
        if (
          typeof h?.id !== "string" ||
          !/^custom-[a-z0-9]{2,40}$/u.test(h.id) ||
          ids.has(h.id) ||
          typeof h.name !== "string" ||
          !h.name.trim()
        )
          continue;
        state.custom.push({ id: h.id, name: h.name.trim().slice(0, 44) });
        ids.add(h.id);
      }
      state.check = {};
      for (let d = 0; d <= today; d++) {
        const values = raw.check[d];
        if (Array.isArray(values))
          state.check[d] = [
            ...new Set(
              values.filter(
                (id) =>
                  ids.has(id) && (d === today || !id.startsWith("custom-")),
              ),
            ),
          ];
      }
    }
  } catch {
    // The sample also works in a restricted file:// browser or private session.
    storageAvailable = false;
  }
  const announce = (message) => {
    q("#notice").textContent = message;
  };
  const save = () => {
    try {
      localStorage.setItem(storeKey, JSON.stringify(state));
      storageAvailable = true;
    } catch {
      storageAvailable = false;
    }
    reportStorage();
  };
  const reportStorage = () => {
    q(".demo-local span:last-child").textContent = storageAvailable
      ? "Sample week · saved on this browser"
      : "Sample week · saved for this tab";
  };
  const svg = (path) => {
    const svgNS = "http://www.w3.org/2000/svg";
    const icon = document.createElementNS(svgNS, "svg");
    icon.setAttribute("viewBox", "0 0 24 24");
    icon.setAttribute("aria-hidden", "true");
    const line = document.createElementNS(svgNS, "path");
    line.setAttribute("d", path);
    icon.append(line);
    return icon;
  };
  const dayName = (n) => names[n] + ", Mar " + (16 + n);
  const listFor = (n) =>
    n >= today
      ? ideas.concat(
          state.custom.map((h) => ({
            ...h,
            note: "Every day",
            icon: "m12 4 2.4 4.9 5.4.8-3.9 3.8.9 5.4-4.8-2.6-4.8 2.6.9-5.4-3.9-3.8 5.4-.8z",
          })),
        )
      : ideas;
  const checked = (id) => (state.check[selected] || []).includes(id);
  const dayButtons = names.map((name, idx) => {
    const item = el("button", "day");
    item.type = "button";
    item.setAttribute(
      "aria-label",
      dayName(idx) + (idx === today ? ", sample today" : ""),
    );
    item.append(el("span", "", name), el("span", "", String(16 + idx)));
    item.addEventListener("click", () => {
      selected = idx;
      render();
    });
    return item;
  });
  q("#week").replaceChildren(...dayButtons);
  function paintProgress() {
    const list = listFor(selected);
    const done = list.filter((h) => checked(h.id)).length;
    const message =
      selected > today
        ? "A day to look forward to"
        : done === list.length
          ? "All done!"
          : done > 0
            ? "A little win."
            : "A fresh start";
    if (q("#bench-message").textContent !== message)
      q("#bench-message").textContent = message;
    q("#bench-count").textContent = done + " of " + list.length + " habits";
    const progress = q("#progress");
    progress.max = list.length;
    progress.value = done;
    progress.setAttribute(
      "aria-valuetext",
      done + " of " + list.length + " habits complete",
    );
  }
  function buildHabit(h) {
    const row = el("button", "habit");
    row.type = "button";
    row.dataset.habit = h.id;
    row.setAttribute("aria-label", h.name);
    row.setAttribute("aria-pressed", String(checked(h.id)));
    row.disabled = selected > today;
    const icon = el("span", "habit-icon");
    if (h.color) {
      icon.style.setProperty("--icon-bg", h.color[0]);
      icon.style.setProperty("--icon-fg", h.color[1]);
    }
    icon.append(svg(h.icon));
    const label = el("span", "label", h.name);
    label.append(el("span", "", h.note));
    const tick = el("span", "tick");
    tick.append(svg("m5 12 4 4 10-10"));
    row.append(icon, label, tick);
    row.addEventListener("click", () => {
      if (selected > today) return;
      const isDone = !checked(h.id);
      const values = new Set(state.check[selected] || []);
      if (isDone) values.add(h.id);
      else values.delete(h.id);
      state.check[selected] = [...values];
      row.setAttribute("aria-pressed", String(isDone));
      if (isDone) row.classList.add("bounce");
      else row.classList.remove("bounce");
      paintProgress();
      save();
      announce(
        h.name +
          (isDone ? " marked done." : " marked not done.") +
          " " +
          q("#bench-count").textContent +
          " done.",
      );
    });
    row.addEventListener("animationend", () => row.classList.remove("bounce"));
    return row;
  }
  function render() {
    q("#bench-heading").textContent =
      selected === today ? "Today" : names[selected];
    q("#bench-date").textContent = dayName(selected);
    dayButtons.forEach((b, idx) =>
      b.setAttribute("aria-pressed", String(idx === selected)),
    );
    q("#future").hidden = selected <= today;
    q("#add-habit").disabled = state.custom.length >= 4;
    q("#add-habit").textContent =
      state.custom.length >= 4 ? "Sample limit reached" : "+ Add a habit";
    q("#habits").replaceChildren(...listFor(selected).map(buildHabit));
    paintProgress();
  }

  const add = q("#add-dialog");
  const input = q("#habit-name");
  const platform = q("#platform-dialog");
  let platformTrigger;
  q("#add-habit").addEventListener("click", () => {
    input.value = "";
    input.setCustomValidity("");
    add.showModal();
  });
  input.addEventListener("input", () => input.setCustomValidity(""));
  q("#habit-form").addEventListener("submit", (event) => {
    event.preventDefault();
    if (state.custom.length >= 4) return;
    const name = input.value.trim();
    if (!name) {
      input.setCustomValidity("Give your habit a name.");
      input.reportValidity();
      return;
    }
    const id =
      "custom-" +
      Date.now().toString(36) +
      Math.random().toString(36).slice(2, 8);
    state.custom.push({ id, name });
    selected = today;
    render();
    save();
    add.close();
    q('[data-habit="' + id + '"]').focus({ preventScroll: true });
    announce(name + " added to Today.");
  });
  q("#reset-demo").addEventListener("click", () => {
    state = sampleState();
    selected = today;
    render();
    save();
    announce("The sample week has been restored.");
  });
  document.querySelectorAll(".platform").forEach((button) => {
    button.addEventListener("click", () => {
      const os = button.dataset.platform;
      platformTrigger = button;
      q("#platform-title").textContent = os + " preview";
      q("#platform-text").textContent =
        "This is a local product demo, not a store install. Try a check-in below; it uses the same sample week as the page.";
      q("#bench-home").style.minHeight = q(".workbench").offsetHeight + "px";
      q("#bench-modal").append(q(".workbench"));
      platform.showModal();
      platform.querySelector(".close").focus();
    });
  });
  document.querySelectorAll("dialog [data-close]").forEach((button) => {
    button.addEventListener("click", () => button.closest("dialog").close());
  });
  document.querySelectorAll("dialog").forEach((dialog) => {
    dialog.addEventListener("click", (event) => {
      if (event.target !== dialog) return;
      const r = dialog.getBoundingClientRect();
      if (
        event.clientX < r.left ||
        event.clientX > r.right ||
        event.clientY < r.top ||
        event.clientY > r.bottom
      )
        dialog.close();
    });
  });
  platform.addEventListener("close", () => {
    q("#bench-home").append(q(".workbench"));
    q("#bench-home").style.removeProperty("min-height");
    if (platform.returnValue === "demo") {
      platform.returnValue = "";
      q("#demo-title").setAttribute("tabindex", "-1");
      q("#demo-title").focus({ preventScroll: true });
      q("#demo").scrollIntoView();
    } else platformTrigger?.focus({ preventScroll: true });
  });
  q("[data-demo-link]").addEventListener("click", () => platform.close("demo"));

  reportStorage();
  render();

  const scene = q(".scene");
  const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
  const pointer = window.matchMedia("(pointer: fine)");
  let frame = 0;
  let visible = true;
  const draw = () => {
    frame = 0;
    const amount =
      !motion.matches && visible ? Math.max(-28, -window.scrollY * 0.047) : 0;
    scene.style.setProperty("--drift", amount + "px");
  };
  const schedule = () => {
    if (!frame) frame = requestAnimationFrame(draw);
  };
  if ("IntersectionObserver" in window) {
    const observer = new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting;
      if (visible) schedule();
    });
    observer.observe(scene);
  }
  window.addEventListener("scroll", schedule, { passive: true });
  scene.addEventListener(
    "pointermove",
    (e) => {
      if (motion.matches || !pointer.matches) return;
      const bounds = scene.getBoundingClientRect();
      const x = (e.clientX - bounds.left) / bounds.width - 0.5;
      const y = (e.clientY - bounds.top) / bounds.height - 0.5;
      scene.style.setProperty("--rx", -y * 14 + "deg");
      scene.style.setProperty("--ry", x * 17 + "deg");
    },
    { passive: true },
  );
  scene.addEventListener("pointerleave", () => {
    scene.style.removeProperty("--rx");
    scene.style.removeProperty("--ry");
  });
  motion.addEventListener("change", schedule);
})();
