/**
 * Changayi — the reading surface.
 *
 * Renders the current reflection into both readers (the desk and the dialog),
 * turns pages cleanly with interactive month-ruler jumps, shows quiet margin
 * notes on saves, and honors deep-link ?day=YYYY-MM-DD parameters.
 */
import {
  observations,
  byDate,
  formatDate,
  categoryName,
  todayIndex,
  localToday,
  isSaved,
  toggleSaved,
  setMood,
  moodForDate,
  monthGroups
} from "./store.js";
import { openCard } from "./share-card.js";
import { cuePageTurn, cueStoneSettle } from "./audio.js";

const readers = Array.from(document.querySelectorAll("[data-reader]"));
const readModal = document.getElementById("read-modal");
const deskSheet = document.querySelector("#today .desk-sheet");
const marginNote = document.getElementById("margin-note");
const marginNoteText = document.getElementById("margin-note-text");
const randomBtn = document.getElementById("random-obs-btn");

function initialIndex() {
  try {
    const requested = new URLSearchParams(window.location.search).get("day");
    if (requested && byDate.has(requested)) return byDate.get(requested);
  } catch (_) {}
  return todayIndex();
}

let current = initialIndex();
let marginTimer = null;

export const getCurrent = () => (observations[current] ? observations[current].date : null);
export const getCurrentIndex = () => current;

function showMarginNote(message) {
  if (!marginNote || !marginNoteText) return;
  marginNoteText.textContent = message;
  marginNote.classList.add("visible");
  window.clearTimeout(marginTimer);
  marginTimer = window.setTimeout(() => {
    marginNote.classList.remove("visible");
  }, 2400);
}

function pulseTurn() {
  if (!deskSheet) return;
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  deskSheet.classList.remove("is-turning");
  // Trigger reflow so rapid clicks still replay the settle transition.
  void deskSheet.offsetWidth;
  deskSheet.classList.add("is-turning");
}

if (deskSheet) {
  deskSheet.addEventListener("animationend", () => deskSheet.classList.remove("is-turning"));
}

function renderText(container, text) {
  const lines = String(text).replace(/\r\n?/g, "\n").split("\n");
  const fragment = document.createDocumentFragment();
  lines.forEach((line, i) => {
    if (line.trim() === "") {
      const gap = document.createElement("span");
      gap.className = "r-line r-line--space";
      gap.setAttribute("aria-hidden", "true");
      fragment.appendChild(gap);
      return;
    }
    const span = document.createElement("span");
    span.className = "r-line";
    span.textContent = line;
    span.style.setProperty("--i", String(i));
    fragment.appendChild(span);
  });
  container.replaceChildren(fragment);
}

function paintSave(entry) {
  const savedNow = isSaved(entry.date);
  readers.forEach((reader) => {
    const button = reader.querySelector('[data-r="save"]');
    const label = reader.querySelector('[data-r="savelabel"]');
    if (button) {
      button.setAttribute("aria-pressed", String(savedNow));
      button.setAttribute("aria-label", savedNow ? "സൂക്ഷിച്ചതിൽ നിന്ന് നീക്കൂ" : "ഈ വരി സൂക്ഷിക്കൂ");
    }
    if (label) label.textContent = savedNow ? "സൂക്ഷിച്ചു" : "സൂക്ഷിക്കൂ";
  });
}

function paintRuler(entry) {
  const monthKey = entry.date.slice(0, 7);
  document.querySelectorAll(".ruler-row").forEach((row) => {
    const isOn = row.dataset.month === monthKey;
    row.classList.toggle("is-on", isOn);
    row.setAttribute("aria-current", isOn ? "true" : "false");
  });
  const foot = document.getElementById("ruler-date");
  if (foot) foot.textContent = formatDate(entry.date);
}

function paint() {
  if (current < 0) return;
  const entry = observations[current];
  const isToday = entry.date === localToday();
  const isFirst = current === 0;
  const isLast = current === observations.length - 1;

  readers.forEach((reader) => {
    const dateEl = reader.querySelector('[data-r="date"]');
    const catEl = reader.querySelector('[data-r="cat"]');
    const textEl = reader.querySelector('[data-r="text"]');
    const todayBtn = reader.querySelector('[data-r="today"]');
    const prevBtn = reader.querySelector('[data-r="prev"]');
    const nextBtn = reader.querySelector('[data-r="next"]');

    if (dateEl) dateEl.textContent = formatDate(entry.date) + (isToday ? " · ഇന്ന്" : "");
    if (catEl) catEl.textContent = categoryName(entry.category);
    if (textEl) renderText(textEl, entry.text);
    if (todayBtn) todayBtn.hidden = isToday;
    if (prevBtn) prevBtn.disabled = isFirst;
    if (nextBtn) nextBtn.disabled = isLast;
  });

  paintSave(entry);
  setMood(moodForDate(entry.date));
  paintRuler(entry);
  document.dispatchEvent(new CustomEvent("changayi:current", { detail: { date: entry.date, index: current } }));
}

function buildRuler() {
  const rows = document.getElementById("ruler-rows");
  if (!rows) return;
  const fragment = document.createDocumentFragment();
  monthGroups.forEach((group) => {
    const row = document.createElement("button");
    row.type = "button";
    row.className = "ruler-row";
    row.dataset.month = group.key;
    row.setAttribute("aria-label", group.label + " — ആദ്യ വരിയിലേക്ക് പോകൂ");
    row.textContent = group.short + " " + String(group.year).slice(2);
    row.addEventListener("click", () => {
      const target = observations[group.items[0]];
      if (!target) return;
      pulseTurn();
      cuePageTurn();
      setDate(target.date);
    });
    fragment.appendChild(row);
  });
  rows.replaceChildren(fragment);
}

export function setDate(date) {
  if (!byDate.has(date)) return false;
  current = byDate.get(date);
  paint();
  return true;
}

export function step(delta) {
  const next = Math.max(0, Math.min(observations.length - 1, current + delta));
  if (next === current) return;
  current = next;
  pulseTurn();
  cuePageTurn();
  paint();
}

export function randomDay() {
  if (observations.length < 2) return;
  let next = current;
  while (next === current) {
    next = Math.floor(Math.random() * observations.length);
  }
  current = next;
  pulseTurn();
  cuePageTurn();
  paint();
}

export function openReading(date) {
  if (!setDate(date)) return;
  if (!readModal || typeof readModal.showModal !== "function") return;
  if (!readModal.open) readModal.showModal();
  const close = readModal.querySelector("[data-close]");
  if (close) close.focus({ preventScroll: true });
}

export function closeReading() {
  if (readModal && readModal.open) readModal.close();
}

/* ---------- Wiring ---------- */

readers.forEach((reader) => {
  reader.addEventListener("click", (event) => {
    const button = event.target.closest("button[data-r]");
    if (!button || current < 0) return;
    const action = button.dataset.r;
    if (action === "prev") step(-1);
    else if (action === "next") step(1);
    else if (action === "today") {
      pulseTurn();
      cuePageTurn();
      setDate(observations[todayIndex()].date);
    } else if (action === "save") {
      const added = toggleSaved(observations[current].date);
      cueStoneSettle(added);
      showMarginNote(added ? "കല്ലുകളിൽ ചേർത്തു." : "കല്ലുകളിൽ നിന്ന് നീക്കി.");
    } else if (action === "share") {
      openCard(observations[current].date);
    }
  });

  reader.addEventListener("keydown", (event) => {
    if (event.target.closest("input, textarea, select")) return;
    if (event.key === "ArrowLeft") {
      event.preventDefault();
      step(-1);
    } else if (event.key === "ArrowRight") {
      event.preventDefault();
      step(1);
    }
  });
});

if (randomBtn) {
  randomBtn.addEventListener("click", randomDay);
}

document.addEventListener("changayi:saved", () => {
  if (current >= 0) paintSave(observations[current]);
});

if (readModal) {
  readModal.addEventListener("click", (event) => {
    if (event.target === readModal) readModal.close();
    if (event.target.closest("[data-close]")) readModal.close();
  });
}

if (observations.length) {
  buildRuler();
  paint();
} else {
  ["year", "light", "discover", "saved"].forEach((id) => {
    const el = document.getElementById(id);
    if (el) el.hidden = true;
  });
}
