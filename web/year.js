/**
 * Changayi — the year of stones.
 *
 * Every day of the collection is a stone in one quiet landscape. The months
 * drift in a loose wave; each month is a small shoal of pebbles. Selecting one
 * opens its reflection. A chronological list gives the same year to keyboard
 * and screen-reader readers.
 */
import {
  observations,
  byDate,
  monthGroups,
  MONTHS_SHORT,
  formatDate,
  todayIndex,
  localToday,
  isSaved
} from "./store.js";
import { openReading, setDate, getCurrent } from "./reader.js";
import { cueStoneSettle } from "./audio.js";

const field = document.getElementById("stone-field");
const canvas = document.getElementById("field-canvas");
const scroller = document.getElementById("field-scroller");
const tip = document.getElementById("field-tip");
const chipsWrap = document.getElementById("month-chips");
const announce = document.getElementById("field-announce");
const listEl = document.getElementById("year-list");
const hint = document.getElementById("field-hint");
const viewButtons = Array.from(document.querySelectorAll("[data-view]"));
const todayBtn = document.getElementById("year-today");

if (!field || !canvas || !observations.length) {
  // Nothing to draw. The rest of the page keeps working.
} else {
  boot();
}

function boot() {
  const W = 1120;
  const H = 560;
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  const stoneByDate = new Map();
  const monthNodes = [];
  let selected = getCurrent() || observations[todayIndex()].date;
  let focusedGroup = -1;

  const hash = (n) => {
    const x = Math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - Math.floor(x);
  };

  /* ---------- Build the landscape ---------- */
  const fragment = document.createDocumentFragment();

  monthGroups.forEach((group, groupIndex) => {
    const cx = 64 + (groupIndex * (W - 128)) / Math.max(1, monthGroups.length - 1);
    const cy = 300 + Math.sin(groupIndex * 0.82 + 0.35) * 86;
    const count = group.items.length;
    const stones = [];

    group.items.forEach((itemIndex, i) => {
      const entry = observations[itemIndex];
      const angle = i * 2.399963 + groupIndex * 1.7;
      const radius = Math.sqrt((i + 0.6) / count);
      const wobble = hash(groupIndex * 97 + i);
      const px = cx + Math.cos(angle) * radius * 40 + (wobble - 0.5) * 9;
      const py =
        cy +
        Math.sin(angle) * radius * 90 * (0.9 + hash(groupIndex * 13 + i) * 0.2) +
        (hash(i * 7 + groupIndex) - 0.5) * 8;

      const stone = document.createElement("span");
      stone.className = "stone";
      stone.dataset.date = entry.date;
      stone.style.left = ((px / W) * 100).toFixed(3) + "%";
      stone.style.top = ((py / H) * 100).toFixed(3) + "%";
      stone.style.setProperty("--w", (5.5 + wobble * 4.5).toFixed(2) + "px");
      stone.style.setProperty("--r", ((hash(i + groupIndex * 31) - 0.5) * 70).toFixed(1) + "deg");
      stone.style.setProperty("--s", (0.9 + wobble * 0.25).toFixed(2));
      stone.style.setProperty("--d", Math.round(hash(itemIndex) * 420) + "ms");
      stone.title = formatDate(entry.date);
      stone.dataset.group = String(groupIndex);
      if (isSaved(entry.date)) stone.classList.add("is-kept");

      stoneByDate.set(entry.date, stone);
      stones.push(stone);
      fragment.appendChild(stone);
    });

    const label = document.createElement("span");
    label.className = "field-month";
    label.dataset.group = String(groupIndex);
    label.style.left = ((cx / W) * 100).toFixed(2) + "%";
    label.style.top = "94.5%";
    label.textContent = MONTHS_SHORT[group.month - 1];
    fragment.appendChild(label);

    monthNodes.push({ group, cx, cy, label, stones });
  });

  canvas.appendChild(fragment);

  /* ---------- Selection ---------- */
  function markSelected(date) {
    const previous = stoneByDate.get(selected);
    if (previous && selected !== date) previous.classList.remove("is-on");
    const next = stoneByDate.get(date);
    if (next) next.classList.add("is-on");
    selected = date;
  }

  function centerOn(date) {
    const stone = stoneByDate.get(date);
    if (!stone || !scroller) return;
    if (scroller.scrollWidth <= scroller.clientWidth + 4) return;
    const target = stone.offsetLeft + stone.offsetWidth / 2 - scroller.clientWidth / 2;
    scroller.scrollTo({
      left: Math.max(0, target),
      behavior: reduceMotion ? "auto" : "smooth"
    });
  }

  function select(date, { center = true } = {}) {
    markSelected(date);
    setDate(date);
    if (center) centerOn(date);
    if (announce) announce.textContent = formatDate(date);
  }

  function clearFocus() {
    focusedGroup = -1;
    monthNodes.forEach((node) => {
      node.label.classList.remove("is-on");
      node.stones.forEach((stone) => stone.classList.remove("is-dim"));
    });
    if (chipsWrap) {
      chipsWrap.querySelectorAll(".chip").forEach((chip) => {
        chip.setAttribute("aria-pressed", String(chip.dataset.all === "1"));
      });
    }
  }

  function focusGroup(groupIndex) {
    if (groupIndex < 0) {
      clearFocus();
      centerOn(selected);
      if (announce) announce.textContent = "വർഷം മുഴുവൻ";
      return;
    }
    focusedGroup = groupIndex;
    monthNodes.forEach((node, index) => {
      const isOn = index === groupIndex;
      node.label.classList.toggle("is-on", isOn);
      node.stones.forEach((stone) => stone.classList.toggle("is-dim", !isOn));
    });
    chipsWrap.querySelectorAll(".chip").forEach((chip) => {
      chip.setAttribute("aria-pressed", String(chip.dataset.group === String(groupIndex)));
    });
    const node = monthNodes[groupIndex];
    const firstDate = observations[node.group.items[0]].date;
    select(firstDate, { center: false });
    if (scroller && scroller.scrollWidth > scroller.clientWidth + 4) {
      const ratio = scroller.scrollWidth;
      scroller.scrollTo({
        left: Math.max(0, (node.cx / W) * ratio - scroller.clientWidth / 2),
        behavior: reduceMotion ? "auto" : "smooth"
      });
    }
    if (announce) announce.textContent = node.group.label + " · " + node.group.items.length + " ദിവസം";
  }

  /* ---------- Month chips ---------- */
  function makeChip(label, { all = false, group = -1 } = {}) {
    const chip = document.createElement("button");
    chip.type = "button";
    chip.className = "chip";
    chip.textContent = label;
    if (all) chip.dataset.all = "1";
    else chip.dataset.group = String(group);
    chip.setAttribute("aria-pressed", all ? "true" : "false");
    chip.addEventListener("click", () => {
      if (all) {
        focusGroup(-1);
        return;
      }
      if (focusedGroup === group) focusGroup(-1);
      else focusGroup(group);
    });
    return chip;
  }

  if (chipsWrap) {
    chipsWrap.appendChild(makeChip("എല്ലാം", { all: true }));
    monthGroups.forEach((group, index) => {
      chipsWrap.appendChild(
        makeChip(group.short + " " + String(group.year).slice(2), { group: index })
      );
    });
  }

  /* ---------- Pointer + keyboard ---------- */
  function nearestStone(x, y) {
    let best = null;
    let bestGap = Infinity;
    stoneByDate.forEach((stone) => {
      const rect = stone.getBoundingClientRect();
      const dx = Math.max(rect.left - x, 0, x - rect.right);
      const dy = Math.max(rect.top - y, 0, y - rect.bottom);
      const gap = Math.hypot(dx, dy);
      if (gap < bestGap) {
        bestGap = gap;
        best = stone;
      }
    });
    return bestGap <= 24 ? best : null;
  }

  function showTip(stone) {
    if (!tip) return;
    const date = stone.dataset.date;
    const entry = observations[byDate.get(date)];
    let preview = "";
    if (entry) {
      const firstLine = (entry.text.split("\n").find((l) => l.trim()) || "").trim();
      preview = firstLine.length > 28 ? firstLine.slice(0, 28) + "…" : firstLine;
    }
    tip.textContent = preview ? formatDate(date) + " · " + preview : formatDate(date);
    tip.style.left = stone.style.left;
    tip.style.top = stone.style.top;
    tip.classList.add("is-on");
  }

  function hideTip() {
    if (tip) tip.classList.remove("is-on");
  }

  let press = null;

  field.addEventListener("pointerdown", (event) => {
    press = { x: event.clientX, y: event.clientY, time: Date.now(), id: event.pointerId };
  });

  field.addEventListener("pointerup", (event) => {
    if (!press || press.id !== event.pointerId) return;
    const moved = Math.hypot(event.clientX - press.x, event.clientY - press.y);
    const held = Date.now() - press.time;
    press = null;
    if (moved > 10 || held > 900) return;
    const stone = nearestStone(event.clientX, event.clientY);
    if (!stone) return;
    cueStoneSettle(true);
    select(stone.dataset.date, { center: false });
    openReading(stone.dataset.date);
  });

  field.addEventListener("pointercancel", () => {
    press = null;
  });

  field.addEventListener("pointerover", (event) => {
    const stone = event.target.closest && event.target.closest(".stone");
    if (stone) showTip(stone);
  });
  field.addEventListener("pointerout", (event) => {
    if (event.target.closest && event.target.closest(".stone")) hideTip();
  });

  field.addEventListener("focus", () => {
    const stone = stoneByDate.get(selected);
    if (stone) showTip(stone);
  });
  field.addEventListener("blur", hideTip);

  field.addEventListener("keydown", (event) => {
    const index = byDate.get(selected) ?? todayIndex();
    let next = null;
    if (event.key === "ArrowRight" || event.key === "ArrowDown") next = index + 1;
    else if (event.key === "ArrowLeft" || event.key === "ArrowUp") next = index - 1;
    else if (event.key === "PageDown") next = index + 7;
    else if (event.key === "PageUp") next = index - 7;
    else if (event.key === "Home") next = todayIndex();
    else if (event.key === "End") next = observations.length - 1;
    else if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      openReading(selected);
      return;
    }
    if (next === null) return;
    event.preventDefault();
    const clamped = Math.max(0, Math.min(observations.length - 1, next));
    select(observations[clamped].date);
    const stone = stoneByDate.get(observations[clamped].date);
    if (stone) showTip(stone);
  });

  if (todayBtn) {
    todayBtn.addEventListener("click", () => {
      const today = localToday();
      select(byDate.has(today) ? today : observations[todayIndex()].date);
    });
  }

  /* ---------- Chronological view ---------- */
  let listBuilt = false;

  function buildList() {
    if (listBuilt || !listEl) return;
    listBuilt = true;
    const monthOfSelection = selected.slice(0, 7);
    monthGroups.forEach((group) => {
      const details = document.createElement("details");
      details.className = "list-month";
      if (group.key === monthOfSelection) details.open = true;

      const summary = document.createElement("summary");
      summary.textContent = group.label;
      const count = document.createElement("span");
      count.className = "list-count";
      count.textContent = group.items.length + " ദിവസം";
      summary.appendChild(count);
      details.appendChild(summary);

      const rows = document.createElement("div");
      rows.className = "list-rows";
      group.items.forEach((itemIndex) => {
        const entry = observations[itemIndex];
        const row = document.createElement("button");
        row.type = "button";
        row.className = "list-row";
        row.dataset.date = entry.date;
        if (entry.date === selected) row.classList.add("is-on");
        const date = document.createElement("span");
        date.className = "list-date";
        date.textContent = formatDate(entry.date).replace(/ \d{4}$/, "");
        const text = document.createElement("span");
        text.className = "list-text";
        text.textContent = entry.text.split("\n").find((line) => line.trim()) || "";
        row.appendChild(date);
        row.appendChild(text);
        row.addEventListener("click", () => {
          cueStoneSettle(true);
          select(entry.date, { center: false });
          openReading(entry.date);
        });
        rows.appendChild(row);
      });
      details.appendChild(rows);
      listEl.appendChild(details);
    });
  }

  function setView(view) {
    const isList = view === "list";
    viewButtons.forEach((button) => {
      button.setAttribute("aria-pressed", String(button.dataset.view === view));
    });
    if (listEl) listEl.hidden = !isList;
    if (field) field.hidden = isList;
    if (scroller) scroller.hidden = isList;
    if (hint) hint.hidden = isList;
    if (isList) buildList();
    else centerOn(selected);
  }

  viewButtons.forEach((button) => {
    button.addEventListener("click", () => setView(button.dataset.view));
  });

  /* ---------- Follow the rest of the page ---------- */
  document.addEventListener("changayi:current", (event) => {
    const date = event.detail.date;
    markSelected(date);
    if (focusedGroup >= 0 && monthNodes[focusedGroup] && monthNodes[focusedGroup].group.key !== date.slice(0, 7)) {
      clearFocus();
    }
    if (listEl && !listEl.hidden) {
      listEl.querySelectorAll(".list-row").forEach((row) => {
        row.classList.toggle("is-on", row.dataset.date === date);
      });
    }
  });

  document.addEventListener("changayi:saved", (event) => {
    const dates = new Set(event.detail.dates || []);
    stoneByDate.forEach((stone, date) => stone.classList.toggle("is-kept", dates.has(date)));
  });

  markSelected(selected);

  if (reduceMotion) {
    field.classList.add("is-ready");
    centerOn(selected);
  } else if ("IntersectionObserver" in window) {
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((entry) => entry.isIntersecting)) {
          observer.disconnect();
          field.classList.add("is-ready");
          centerOn(selected);
        }
      },
      { rootMargin: "120px" }
    );
    observer.observe(field);
  } else {
    field.classList.add("is-ready");
    centerOn(selected);
  }
}
