/**
 * Changayi — discovery.
 *
 * Search the reflections by word, category, tag or month. Results are short
 * editorial cards; opening one reads the original text in the reading dialog.
 */
import {
  observations,
  categoryName,
  CATEGORY_ORDER,
  monthGroups,
  formatDate
} from "./store.js";
import { openReading } from "./reader.js";

const search = document.getElementById("disc-search");
const monthSelect = document.getElementById("disc-month");
const catWrap = document.getElementById("disc-cats");
const tagWrap = document.getElementById("disc-tags");
const countEl = document.getElementById("disc-count");
const results = document.getElementById("disc-results");
const moreBtn = document.getElementById("disc-more");

if (results) boot();

function boot() {
  const state = { query: "", category: "all", tag: "all", month: "all", shown: 24 };

  /* ---------- Filters ---------- */
  const allChip = document.createElement("button");
  allChip.type = "button";
  allChip.className = "chip";
  allChip.textContent = "എല്ലാം";
  allChip.dataset.category = "all";
  allChip.setAttribute("aria-pressed", "true");
  allChip.addEventListener("click", () => setCategory("all"));
  catWrap.appendChild(allChip);

  CATEGORY_ORDER.forEach((key) => {
    const total = observations.filter((entry) => entry.category === key).length;
    const chip = document.createElement("button");
    chip.type = "button";
    chip.className = "chip";
    chip.dataset.category = key;
    chip.setAttribute("aria-pressed", "false");
    chip.textContent = categoryName(key) + " · " + total;
    chip.addEventListener("click", () => setCategory(key));
    catWrap.appendChild(chip);
  });

  const tagCounts = new Map();
  observations.forEach((entry) => {
    entry.tags.forEach((tag) => tagCounts.set(tag, (tagCounts.get(tag) || 0) + 1));
  });
  const topTags = Array.from(tagCounts.entries())
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .slice(0, 18);

  const anyTag = document.createElement("button");
  anyTag.type = "button";
  anyTag.className = "chip";
  anyTag.textContent = "ഏത് വിഷയവും";
  anyTag.dataset.tag = "all";
  anyTag.setAttribute("aria-pressed", "true");
  anyTag.addEventListener("click", () => setTag("all"));
  tagWrap.appendChild(anyTag);

  topTags.forEach(([tag, count]) => {
    const chip = document.createElement("button");
    chip.type = "button";
    chip.className = "chip";
    chip.dataset.tag = tag;
    chip.setAttribute("aria-pressed", "false");
    chip.textContent = tag + " · " + count;
    chip.addEventListener("click", () => setTag(tag));
    tagWrap.appendChild(chip);
  });

  if (monthSelect) {
    const all = document.createElement("option");
    all.value = "all";
    all.textContent = "ഏത് മാസവും";
    monthSelect.appendChild(all);
    monthGroups.forEach((group) => {
      const option = document.createElement("option");
      option.value = group.key;
      option.textContent = group.label;
      monthSelect.appendChild(option);
    });
    monthSelect.addEventListener("change", () => {
      state.month = monthSelect.value;
      state.shown = 24;
      render();
    });
  }

  function setCategory(key) {
    state.category = key;
    state.shown = 24;
    catWrap.querySelectorAll(".chip").forEach((chip) => {
      chip.setAttribute("aria-pressed", String(chip.dataset.category === key));
    });
    render();
  }

  function setTag(tag) {
    state.tag = tag;
    state.shown = 24;
    tagWrap.querySelectorAll(".chip").forEach((chip) => {
      chip.setAttribute("aria-pressed", String(chip.dataset.tag === tag));
    });
    render();
  }

  /* ---------- Matching ---------- */
  function matches(entry) {
    if (state.category !== "all" && entry.category !== state.category) return false;
    if (state.tag !== "all" && !entry.tags.includes(state.tag)) return false;
    if (state.month !== "all" && !entry.date.startsWith(state.month)) return false;
    const query = state.query.trim().toLowerCase();
    if (!query) return true;
    const haystack = [
      entry.text,
      categoryName(entry.category),
      entry.category,
      entry.date,
      entry.tags.join(" "),
      formatDate(entry.date)
    ]
      .join(" ")
      .toLowerCase();
    return haystack.includes(query);
  }

  /* ---------- Render ---------- */
  function card(entry) {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "result-card";
    button.dataset.date = entry.date;

    const meta = document.createElement("span");
    meta.className = "result-meta";
    const date = document.createElement("span");
    date.textContent = formatDate(entry.date);
    const cat = document.createElement("span");
    cat.className = "result-cat";
    cat.textContent = categoryName(entry.category);
    meta.append(date, cat);

    const text = document.createElement("p");
    text.className = "result-text";
    text.textContent = entry.text;

    const tags = document.createElement("span");
    tags.className = "result-tags";
    tags.textContent = entry.tags.slice(0, 4).join(" · ");

    button.append(meta, text, tags);
    button.addEventListener("click", () => openReading(entry.date));
    return button;
  }

  function render() {
    const found = observations.filter(matches);
    if (countEl) {
      countEl.textContent =
        found.length === observations.length
          ? observations.length + " വരികളിൽ എല്ലാം"
          : found.length + " വരികൾ";
    }
    const visible = found.slice(0, state.shown);
    const fragment = document.createDocumentFragment();
    if (!visible.length) {
      const empty = document.createElement("p");
      empty.className = "disc-empty";
      empty.textContent = "ഒന്നും കണ്ടെത്തിയില്ല. വേറൊരു വാക്ക് തിരയൂ.";
      fragment.appendChild(empty);
    } else {
      visible.forEach((entry) => fragment.appendChild(card(entry)));
    }
    results.replaceChildren(fragment);
    if (moreBtn) moreBtn.hidden = found.length <= state.shown;
  }

  let timer = null;
  if (search) {
    search.addEventListener("input", () => {
      window.clearTimeout(timer);
      timer = window.setTimeout(() => {
        state.query = search.value;
        state.shown = 24;
        render();
      }, 160);
    });
  }

  if (moreBtn) {
    moreBtn.addEventListener("click", () => {
      state.shown += 24;
      render();
    });
  }

  render();
}
