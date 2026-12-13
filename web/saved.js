/**
 * Changayi — saved stones.
 *
 * The shelf of kept reflections. Stored in this browser only, with the 3D
 * cairn growing beside it. Nothing leaves the device.
 */
import {
  observations,
  byDate,
  savedDates,
  removeSaved,
  categoryName,
  formatDate
} from "./store.js";
import { openReading } from "./reader.js";

const list = document.getElementById("saved-list");
const countEl = document.getElementById("cairn-count");
const stage = document.getElementById("cairn-stage");
const canvas = document.getElementById("cairn-canvas");

if (list) boot();

function boot() {
  let cairn = null;
  let cairnWanted = false;

  list.addEventListener("click", (event) => {
    const remove = event.target.closest("[data-remove]");
    if (remove) {
      removeSaved(remove.dataset.remove);
      return;
    }
    const open = event.target.closest("[data-open]");
    if (open) openReading(open.dataset.open);
  });

  function render() {
    const dates = savedDates().reverse();
    if (countEl) {
      countEl.textContent = dates.length === 1 ? "1 കല്ല്" : dates.length + " കല്ലുകൾ";
    }
    if (cairn) cairn.setCount(Math.max(1, dates.length));

    if (!dates.length) {
      const empty = document.createElement("div");
      empty.className = "saved-empty";
      const title = document.createElement("p");
      title.textContent = "ഇതുവരെ ഒരു കല്ലുമില്ല.";
      const hint = document.createElement("span");
      hint.textContent = "ഇഷ്ടമായ ഒരു വരി സൂക്ഷിച്ചുനോക്കൂ — അത് ഇവിടെ ഒരു കല്ലായി ഇരിക്കും.";
      const link = document.createElement("a");
      link.href = "#today";
      link.className = "quiet-link";
      link.textContent = "ഇന്നത്തെ വരി കാണൂ →";
      empty.append(title, hint, link);
      list.replaceChildren(empty);
      return;
    }

    const fragment = document.createDocumentFragment();
    dates.forEach((date) => {
      const entry = observations[byDate.get(date)];
      const card = document.createElement("article");
      card.className = "saved-card";

      const open = document.createElement("button");
      open.type = "button";
      open.className = "saved-open";
      open.dataset.open = date;

      const meta = document.createElement("span");
      meta.className = "saved-meta";
      const day = document.createElement("span");
      day.textContent = formatDate(date);
      const cat = document.createElement("span");
      cat.className = "result-cat";
      cat.textContent = categoryName(entry.category);
      meta.append(day, cat);

      const text = document.createElement("p");
      text.className = "result-text";
      text.textContent = entry.text;

      open.append(meta, text);

      const remove = document.createElement("button");
      remove.type = "button";
      remove.className = "saved-remove";
      remove.dataset.remove = date;
      remove.setAttribute("aria-label", formatDate(date) + " — സൂക്ഷിച്ചതിൽ നിന്ന് നീക്കൂ");
      remove.textContent = "നീക്കൂ";

      card.append(open, remove);
      fragment.appendChild(card);
    });
    list.replaceChildren(fragment);
  }

  async function startCairn() {
    if (cairnWanted || !stage || !canvas) return;
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduceMotion) return;
    cairnWanted = true;
    try {
      const module = await import("/cairn-3d.js");
      cairn = await module.initCairn3D({
        container: stage,
        canvas,
        initialSurface: document.documentElement.getAttribute("data-surface") || "paper",
        baseCount: Math.max(1, savedDates().length)
      });
      if (cairn) cairn.setCount(Math.max(1, savedDates().length));
    } catch (_) {
      // The inline SVG cairn stays.
    }
  }

  if (stage && "IntersectionObserver" in window) {
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((entry) => entry.isIntersecting)) {
          observer.disconnect();
          startCairn();
        }
      },
      { rootMargin: "200px" }
    );
    observer.observe(stage);
  } else {
    startCairn();
  }

  document.addEventListener("changayi:surface", (event) => {
    if (cairn) cairn.setSurface(event.detail.surface);
  });

  document.addEventListener("changayi:saved", render);
  render();
}
