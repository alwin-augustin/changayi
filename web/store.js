/**
 * Changayi — the collection and the small local state around it.
 *
 * The observation year is inlined into the page by web/build_year.py as
 * [date, category, text, tags]. Everything else reads from here: the reading
 * desk, the stone field, discovery and the saved shelf. Nothing leaves the
 * browser.
 */

export const MONTHS = [
  "ജനുവരി", "ഫെബ്രുവരി", "മാർച്ച്", "ഏപ്രിൽ", "മേയ്", "ജൂൺ",
  "ജൂലൈ", "ഓഗസ്റ്റ്", "സെപ്റ്റംബർ", "ഒക്ടോബർ", "നവംബർ", "ഡിസംബർ"
];
export const MONTHS_SHORT = [
  "ജനു", "ഫെബ", "മാർ", "ഏപ്ര", "മേയ്", "ജൂൺ",
  "ജൂലൈ", "ഓഗ", "സെപ്റ്റ", "ഒക്ടോ", "നവം", "ഡിസ"
];
export const CATEGORY = {
  notice: "ശ്രദ്ധ",
  perspective: "വീക്ഷണം",
  relief: "ആശ്വാസം",
  continue: "തുടർച്ച",
  wonder: "അത്ഭുതം",
  smile: "ചിരി"
};
export const CATEGORY_ORDER = ["notice", "perspective", "relief", "continue", "wonder", "smile"];

/** One mood per month band of the year. Purely the light, not the content. */
export const BAND_MOODS = [
  "dawn", "dawn", "morning", "morning", "gold", "gold", "dusk",
  "rain", "rain", "rain", "dusk", "rain", "night"
];

export const MOODS = [
  { key: "dawn", name: "പുലരി", months: "നവംബർ – ഡിസംബർ 2026", tint: "rgba(214, 150, 120, 0.24)" },
  { key: "morning", name: "രാവിലെ", months: "ജനുവരി – ഫെബ്രുവരി 2027", tint: "rgba(240, 200, 140, 0.26)" },
  { key: "gold", name: "വെയിൽ", months: "മാർച്ച് – ഏപ്രിൽ 2027", tint: "rgba(214, 138, 74, 0.26)" },
  { key: "rain", name: "മഴ", months: "ജൂൺ – ഓഗസ്റ്റ്, ഒക്ടോബർ 2027", tint: "rgba(120, 142, 152, 0.24)" },
  { key: "dusk", name: "സന്ധ്യ", months: "മേയ്, സെപ്റ്റംബർ 2027", tint: "rgba(198, 112, 70, 0.24)" },
  { key: "night", name: "രാത്രി", months: "നവംബർ 2027", tint: "rgba(110, 122, 172, 0.26)" }
];

export const SAVE_KEY = "changayi-saved-stones";
const LEGACY_KEY = "changayi-year-kept";
const SURFACE_KEY = "changayi-surface";

const dataEl = document.getElementById("year-data");
let rows = [];
try {
  rows = JSON.parse((dataEl && dataEl.textContent) || "[]");
} catch (_) {
  rows = [];
}

export const observations = (Array.isArray(rows) ? rows : [])
  .filter((row) => Array.isArray(row) && typeof row[0] === "string" && typeof row[2] === "string")
  .map((row) => ({
    date: row[0],
    category: String(row[1] || ""),
    text: row[2],
    tags: Array.isArray(row[3]) ? row[3].filter((t) => typeof t === "string") : []
  }))
  .sort((a, b) => (a.date < b.date ? -1 : a.date > b.date ? 1 : 0));

export const hasData = observations.length > 0;
export const byDate = new Map(observations.map((entry, index) => [entry.date, index]));

export const categoryName = (key) => CATEGORY[key] || key;

const pad = (n) => String(n).padStart(2, "0");

export function localToday() {
  const now = new Date();
  return now.getFullYear() + "-" + pad(now.getMonth() + 1) + "-" + pad(now.getDate());
}

export function formatDate(date) {
  const [year, month, day] = date.split("-").map(Number);
  return day + " " + MONTHS[month - 1] + " " + year;
}

export function shortDate(date) {
  const [, month, day] = date.split("-").map(Number);
  return day + " " + MONTHS_SHORT[month - 1];
}

export function todayIndex() {
  if (!observations.length) return -1;
  const key = localToday();
  if (byDate.has(key)) return byDate.get(key);
  let best = 0;
  for (let i = 0; i < observations.length; i++) {
    if (observations[i].date <= key) best = i;
    else break;
  }
  return best;
}

/** Month bands in date order: {key, year, month, label, short, items[]}. */
export const monthGroups = [];
{
  let cursor = null;
  observations.forEach((entry, index) => {
    const key = entry.date.slice(0, 7);
    if (!cursor || cursor.key !== key) {
      const [year, month] = entry.date.split("-").map(Number);
      cursor = {
        key,
        year,
        month,
        label: MONTHS[month - 1] + " " + year,
        short: MONTHS_SHORT[month - 1],
        items: []
      };
      monthGroups.push(cursor);
    }
    cursor.items.push(index);
  });
}

export const groupIndexForDate = (date) => monthGroups.findIndex((group) => group.key === date.slice(0, 7));

export function moodForDate(date) {
  const group = groupIndexForDate(date);
  return BAND_MOODS[group] || "dawn";
}

export function sampleForMood(key) {
  const groupIndex = BAND_MOODS.indexOf(key);
  const group = monthGroups[groupIndex];
  if (!group) return observations[0] ? observations[0].date : null;
  return observations[group.items[Math.floor(group.items.length / 2)]].date;
}

/* ---------- Saved stones (local only) ---------- */

function loadSaved() {
  const found = new Set();
  const read = (key) => {
    try {
      const value = JSON.parse(localStorage.getItem(key) || "[]");
      if (Array.isArray(value)) {
        value.forEach((date) => {
          if (typeof date === "string" && byDate.has(date)) found.add(date);
        });
      }
    } catch (_) {}
  };
  read(SAVE_KEY);
  read(LEGACY_KEY);
  return found;
}

export const saved = loadSaved();
export const isSaved = (date) => saved.has(date);
export const savedDates = () => Array.from(saved).sort();

function persistSaved() {
  try {
    localStorage.setItem(SAVE_KEY, JSON.stringify(savedDates()));
    if (localStorage.getItem(LEGACY_KEY) !== null) localStorage.removeItem(LEGACY_KEY);
  } catch (_) {}
  document.dispatchEvent(new CustomEvent("changayi:saved", { detail: { dates: savedDates() } }));
}

export function toggleSaved(date) {
  if (!byDate.has(date)) return false;
  if (saved.has(date)) saved.delete(date);
  else saved.add(date);
  persistSaved();
  return saved.has(date);
}

export function removeSaved(date) {
  if (!saved.has(date)) return;
  saved.delete(date);
  persistSaved();
}

persistSaved();

/* ---------- Surface + mood ---------- */

export const SURFACES = ["paper", "clay", "cotton", "charcoal"];

export function currentSurface() {
  const value = document.documentElement.getAttribute("data-surface");
  return SURFACES.includes(value) ? value : "paper";
}

export function setSurface(name, persist = true) {
  if (!SURFACES.includes(name)) return;
  document.documentElement.setAttribute("data-surface", name);
  if (persist) {
    try {
      localStorage.setItem(SURFACE_KEY, name);
    } catch (_) {}
  }
  document.dispatchEvent(new CustomEvent("changayi:surface", { detail: { surface: name } }));
}

let mood = document.documentElement.getAttribute("data-mood") || "dawn";

export function setMood(key, persist = true) {
  if (!MOODS.some((item) => item.key === key)) return;
  if (key === mood && document.documentElement.getAttribute("data-mood") === key) return;
  mood = key;
  document.documentElement.setAttribute("data-mood", key);
  if (persist) {
    try {
      localStorage.setItem("changayi-mood", key);
    } catch (_) {}
  }
  document.dispatchEvent(new CustomEvent("changayi:mood", { detail: { mood: key } }));
}

export const getMood = () => mood;
