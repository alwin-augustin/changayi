/**
 * Changayi — the page itself.
 *
 * Keeps the seven scenes in one quiet flow: surfaces, the menu, the mood-aware
 * acoustic soundscape, scroll progress thread, interactive card style slips,
 * and lazy loading of the year, discovery and saved shelf modules.
 */
import {
  MOODS,
  observations,
  byDate,
  sampleForMood,
  formatDate,
  savedDates,
  setSurface,
  setMood,
  getMood,
  currentSurface
} from "./store.js";
import { openReading, getCurrent } from "./reader.js";
import { openCard } from "./share-card.js";
import { initSound, cueSurfaceTouch, cueStoneSettle } from "./audio.js";

const THEME = { paper: "#F2EDE0", clay: "#E7D5C3", cotton: "#FAF7F0", charcoal: "#231F1B" };
const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

/* ---------- Surfaces ---------- */
const surfaceButtons = Array.from(document.querySelectorAll("[data-surface-set]"));
const cardSurfaceButtons = Array.from(document.querySelectorAll("[data-card-surface-set]"));
const stylesGrid = document.getElementById("styles-grid");
let cardSurfaceMode = "paper";

function syncTourTodayShot(surface) {
  const firstTab = document.querySelector(".tour-tab");
  const phoneImg = document.getElementById("tour-phone-img");
  if (!firstTab) return;
  const want = (surface === "charcoal" ? "/assets/shot_night.png" : "/assets/shot_today.png") + "?v=2";
  firstTab.dataset.shot = want;
  if (phoneImg && firstTab.getAttribute("aria-selected") === "true") {
    const curPath = new URL(phoneImg.src, location.origin).pathname;
    const wantPath = new URL(want, location.origin).pathname;
    if (curPath !== wantPath) phoneImg.src = want;
  }
}

function paintSurface(surface) {
  surfaceButtons.forEach((button) => {
    button.setAttribute("aria-pressed", String(button.dataset.surfaceSet === surface));
  });
  const meta = document.querySelector('meta[name="theme-color"]');
  if (meta) meta.setAttribute("content", THEME[surface] || THEME.paper);
  syncTourTodayShot(surface);
}

surfaceButtons.forEach((button) => {
  button.addEventListener("click", () => {
    const next = button.dataset.surfaceSet;
    setSurface(next);
    cueSurfaceTouch(next);
  });
});
document.addEventListener("changayi:surface", (event) => paintSurface(event.detail.surface));
paintSurface(currentSurface());

function paintCardSurface(surface) {
  cardSurfaceMode = surface;
  if (stylesGrid) stylesGrid.setAttribute("data-card-surface", surface);
  cardSurfaceButtons.forEach((button) => {
    button.setAttribute("aria-pressed", String(button.dataset.cardSurfaceSet === surface));
  });
}

cardSurfaceButtons.forEach((button) => {
  button.addEventListener("click", () => {
    paintCardSurface(button.dataset.cardSurfaceSet);
    cueSurfaceTouch(button.dataset.cardSurfaceSet);
  });
});
paintCardSurface("paper");

/* ---------- Interactive card style slips in Scene 7 ---------- */
if (stylesGrid) {
  stylesGrid.addEventListener("click", (event) => {
    const slip = event.target.closest("[data-style-open]");
    if (!slip) return;
    const activeDate = getCurrent() || (observations[0] && observations[0].date);
    if (!activeDate) return;
    openCard(activeDate, {
      surface: cardSurfaceMode,
      style: slip.dataset.styleOpen
    });
  });
}

/* ---------- Saved count in the header ---------- */
const navCount = document.getElementById("saved-count");

function paintSavedCount() {
  if (!navCount) return;
  const total = savedDates().length;
  navCount.textContent = String(total);
  navCount.hidden = total === 0;
}

document.addEventListener("changayi:saved", paintSavedCount);
paintSavedCount();

/* ---------- Menu ---------- */
const menuToggle = document.getElementById("menu-toggle");
const menuPanel = document.getElementById("menu-panel");

function setMenu(open) {
  if (!menuToggle || !menuPanel) return;
  menuPanel.hidden = !open;
  menuToggle.setAttribute("aria-expanded", String(open));
}

if (menuToggle && menuPanel) {
  menuToggle.addEventListener("click", () => setMenu(menuPanel.hidden));
  menuPanel.addEventListener("click", (event) => {
    if (event.target.closest("a")) setMenu(false);
  });
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && !menuPanel.hidden) {
      setMenu(false);
      menuToggle.focus();
    }
  });
  document.addEventListener("pointerdown", (event) => {
    if (menuPanel.hidden) return;
    if (event.target.closest("#menu-panel, #menu-toggle")) return;
    setMenu(false);
  });
}

/* ---------- Sound ---------- */
initSound(document.getElementById("sound-toggle"));

/* ---------- Scroll thread + active scene nav ---------- */
const scrollThread = document.querySelector(".scroll-thread");
const sceneLinks = Array.from(document.querySelectorAll('.scene-nav a[href^="#"], .menu-panel a[href^="#"]'));
const trackedScenes = Array.from(document.querySelectorAll("main > section[id]"));
let scrollRaf = null;

function syncScrollChrome() {
  scrollRaf = null;
  const maxScroll = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
  const progress = Math.max(0, Math.min(1, window.scrollY / maxScroll));
  if (scrollThread) {
    scrollThread.style.transform = "scaleX(" + progress.toFixed(4) + ")";
  }

  let activeId = "";
  const focusY = window.innerHeight * 0.36;
  for (const sec of trackedScenes) {
    const rect = sec.getBoundingClientRect();
    if (rect.top <= focusY && rect.bottom >= 120) {
      activeId = sec.id;
    }
  }
  sceneLinks.forEach((link) => {
    const targetId = (link.getAttribute("href") || "").slice(1);
    const isOn = activeId !== "" && targetId === activeId;
    link.classList.toggle("is-active", isOn);
    if (isOn) link.setAttribute("aria-current", "location");
    else link.removeAttribute("aria-current");
  });
}

window.addEventListener(
  "scroll",
  () => {
    if (scrollRaf !== null) return;
    scrollRaf = window.requestAnimationFrame(syncScrollChrome);
  },
  { passive: true }
);
window.addEventListener("resize", () => {
  if (window.innerWidth > 860 && menuPanel && !menuPanel.hidden) setMenu(false);
  syncScrollChrome();
}, { passive: true });
syncScrollChrome();

/* ---------- Reveal on scroll ---------- */
const revealNodes = Array.from(document.querySelectorAll(".reveal"));

if (reduceMotion || !("IntersectionObserver" in window)) {
  revealNodes.forEach((node) => node.classList.add("is-in"));
} else {
  const revealObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-in");
        revealObserver.unobserve(entry.target);
      });
    },
    { rootMargin: "0px 0px -12% 0px", threshold: 0.08 }
  );
  revealNodes.forEach((node) => revealObserver.observe(node));
}

/* ---------- App tour tabs ---------- */
const tourTabs = Array.from(document.querySelectorAll(".tour-tab"));
const tourImage = document.getElementById("tour-phone-img");
const tourCaption = document.getElementById("tour-caption");

function selectTour(tab) {
  tourTabs.forEach((item) => {
    const isOn = item === tab;
    item.setAttribute("aria-selected", String(isOn));
    item.tabIndex = isOn ? 0 : -1;
  });
  if (tourImage) {
    tourImage.src = tab.dataset.shot;
    tourImage.alt = tab.dataset.alt || "";
  }
  if (tourCaption) tourCaption.textContent = tab.dataset.caption || "";
}

tourTabs.forEach((tab, index) => {
  tab.addEventListener("click", () => selectTour(tab));
  tab.addEventListener("keydown", (event) => {
    let next = null;
    if (event.key === "ArrowDown" || event.key === "ArrowRight") next = (index + 1) % tourTabs.length;
    else if (event.key === "ArrowUp" || event.key === "ArrowLeft")
      next = (index - 1 + tourTabs.length) % tourTabs.length;
    else if (event.key === "Home") next = 0;
    else if (event.key === "End") next = tourTabs.length - 1;
    if (next === null) return;
    event.preventDefault();
    tourTabs[next].focus();
    selectTour(tourTabs[next]);
  });
});

/* ---------- The light through the year ---------- */
const moodGrid = document.getElementById("mood-grid");

function paintMoodCards(key) {
  if (!moodGrid) return;
  moodGrid.querySelectorAll(".mood-card").forEach((card) => {
    const isOn = card.dataset.mood === key;
    card.setAttribute("aria-pressed", String(isOn));
    card.classList.toggle("is-on", isOn);
  });
}

if (moodGrid) {
  const fragment = document.createDocumentFragment();
  MOODS.forEach((mood) => {
    const date = sampleForMood(mood.key);
    if (!date) return;
    const entry = observations[byDate.get(date)];

    const card = document.createElement("button");
    card.type = "button";
    card.className = "mood-card";
    card.dataset.mood = mood.key;
    card.setAttribute("aria-pressed", "false");
    card.style.setProperty("--mood-card-a", mood.tint);

    const name = document.createElement("span");
    name.className = "mood-name";
    name.textContent = mood.name;

    const months = document.createElement("span");
    months.className = "mood-months";
    months.textContent = mood.months;

    const line = document.createElement("span");
    line.className = "mood-line";
    line.textContent = entry.text;

    const dateEl = document.createElement("span");
    dateEl.className = "mood-date";
    dateEl.textContent = formatDate(date);

    const hint = document.createElement("span");
    hint.className = "mood-hint";
    hint.textContent = "ആ ദിവസം വായിക്കൂ →";

    card.append(name, months, line, dateEl, hint);
    card.addEventListener("click", () => {
      cueStoneSettle(true);
      setMood(mood.key);
      openReading(date);
    });
    fragment.appendChild(card);
  });
  moodGrid.appendChild(fragment);
  paintMoodCards(getMood());
}

document.addEventListener("changayi:mood", (event) => paintMoodCards(event.detail.mood));

/* ---------- Lazy scenes ---------- */
const loaded = new Set();

function loadWhenNear(id, importer) {
  const node = document.getElementById(id);
  if (!node || loaded.has(id)) return;
  const load = () => {
    if (loaded.has(id)) return;
    loaded.add(id);
    importer().catch((error) => console.warn("Changayi: could not load", id, error));
  };
  if (!("IntersectionObserver" in window)) {
    load();
    return;
  }
  const observer = new IntersectionObserver(
    (entries) => {
      if (!entries.some((entry) => entry.isIntersecting)) return;
      observer.disconnect();
      load();
    },
    { rootMargin: "700px 0px" }
  );
  observer.observe(node);
}

loadWhenNear("year", () => import("./year.js"));
loadWhenNear("discover", () => import("./discover.js"));
loadWhenNear("saved", () => import("./saved.js"));
