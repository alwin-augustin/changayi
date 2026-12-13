/**
 * Changayi — browser share card studio.
 *
 * Draws the active observation onto a 1080x1350 (4:5) canvas with selectable
 * physical surfaces (paper, clay, cotton, charcoal) and 6 typographic card
 * styles (താൾ, ശാന്തം, കുറിപ്പ്, ഇടവേള, ഒഴുക്ക്, ഓർമ്മ). Everything runs locally
 * in the browser and never leaves the device.
 */
import { observations, byDate, formatDate, categoryName, currentSurface } from "./store.js";
import { cueCardPress } from "./audio.js";

const dialog = document.getElementById("card-modal");
const canvas = document.getElementById("card-canvas");
const downloadBtn = document.getElementById("card-download");
const shareBtn = document.getElementById("card-share");
const surfaceButtons = Array.from(document.querySelectorAll("[data-card-modal-surface]"));
const styleButtons = Array.from(document.querySelectorAll("[data-card-modal-style]"));
const statusEl = document.getElementById("card-status");

const SURFACES = {
  paper: {
    bgTop: "#F8F4E8",
    bgBot: "#EAE2CE",
    glow: "rgba(255, 252, 244, 0.92)",
    ink: "#26221B",
    muted: "#6A6256",
    accent: "#8E5230",
    hairline: "rgba(38, 34, 27, 0.14)",
    rule: "rgba(38, 34, 27, 0.055)",
    seal: "#7C8A63",
    grainDot: "rgba(38, 34, 27, 0.025)"
  },
  clay: {
    bgTop: "#F1E4D6",
    bgBot: "#DEC9B4",
    glow: "rgba(255, 244, 234, 0.62)",
    ink: "#2B211C",
    muted: "#655246",
    accent: "#864226",
    hairline: "rgba(43, 33, 28, 0.15)",
    rule: "rgba(43, 33, 28, 0.055)",
    seal: "#7A755F",
    grainDot: "rgba(43, 33, 28, 0.028)"
  },
  cotton: {
    bgTop: "#FDFCF7",
    bgBot: "#EFEBE0",
    glow: "rgba(255, 255, 255, 0.95)",
    ink: "#211E19",
    muted: "#666157",
    accent: "#8E5230",
    hairline: "rgba(33, 30, 25, 0.12)",
    rule: "rgba(33, 30, 25, 0.045)",
    seal: "#7C8A63",
    grainDot: "rgba(33, 30, 25, 0.02)"
  },
  charcoal: {
    bgTop: "#2B2622",
    bgBot: "#1B1814",
    glow: "rgba(225, 169, 126, 0.09)",
    ink: "#EDE7DC",
    muted: "#BCB2A2",
    accent: "#E1A97E",
    hairline: "rgba(237, 231, 220, 0.16)",
    rule: "rgba(237, 231, 220, 0.055)",
    seal: "#A7B58E",
    grainDot: "rgba(255, 250, 240, 0.028)"
  }
};

const VALID_STYLES = new Set(["warm", "quiet", "note", "pause", "flow", "memory"]);

let currentDate = null;
let cardSurface = "paper";
let cardStyle = "warm";
let shareFile = null;
let grainCacheKey = null;
let grainCanvas = null;

function getGrainPattern(ctx, dotColor) {
  if (grainCacheKey !== dotColor) {
    grainCacheKey = dotColor;
    const tile = document.createElement("canvas");
    tile.width = 160;
    tile.height = 160;
    const gctx = tile.getContext("2d");
    gctx.fillStyle = dotColor;
    for (let i = 0; i < 420; i++) {
      const x = Math.floor(Math.random() * 160);
      const y = Math.floor(Math.random() * 160);
      const r = Math.random() > 0.65 ? 1.4 : 0.9;
      gctx.fillRect(x, y, r, r);
    }
    grainCanvas = tile;
  }
  return ctx.createPattern(grainCanvas, "repeat");
}

function wrap(ctx, text, maxWidth) {
  const out = [];
  String(text)
    .replace(/\r\n?/g, "\n")
    .split("\n")
    .forEach((paragraph) => {
      if (!paragraph.trim()) {
        out.push("");
        return;
      }
      let line = "";
      paragraph.split(/\s+/).forEach((word) => {
        const test = line ? line + " " + word : word;
        if (line && ctx.measureText(test).width > maxWidth) {
          out.push(line);
          line = word;
        } else {
          line = test;
        }
      });
      out.push(line);
    });
  return out;
}

function toBlob() {
  return new Promise((resolve) => {
    if (!canvas || typeof canvas.toBlob !== "function") return resolve(null);
    canvas.toBlob(resolve, "image/png");
  });
}

function paintPickers() {
  surfaceButtons.forEach((btn) => {
    btn.setAttribute("aria-pressed", String(btn.dataset.cardModalSurface === cardSurface));
  });
  styleButtons.forEach((btn) => {
    btn.setAttribute("aria-pressed", String(btn.dataset.cardModalStyle === cardStyle));
  });
}

function drawStoneMark(ctx, cx, cy, pal) {
  ctx.save();
  ctx.translate(cx, cy);
  ctx.fillStyle = pal.seal;
  ctx.beginPath();
  ctx.moveTo(-14, 2);
  ctx.bezierCurveTo(-16, -9, -4, -14, 7, -11);
  ctx.bezierCurveTo(16, -8, 17, 4, 8, 9);
  ctx.bezierCurveTo(-2, 13, -12, 10, -14, 2);
  ctx.closePath();
  ctx.fill();

  ctx.strokeStyle = pal.bgTop;
  ctx.lineWidth = 2.1;
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(-6, 1);
  ctx.bezierCurveTo(-4, -5, 4, -5, 6, 0);
  ctx.bezierCurveTo(6, 5, -1, 6, -3, 3);
  ctx.stroke();
  ctx.restore();
}

async function draw() {
  const index = byDate.get(currentDate);
  if (index === undefined || !canvas) return;
  const entry = observations[index];
  const pal = SURFACES[cardSurface] || SURFACES.paper;
  const ctx = canvas.getContext("2d");
  const W = canvas.width;
  const H = canvas.height;

  try {
    await Promise.all([
      document.fonts.load("400 58px Chilanka"),
      document.fonts.load("400 30px Manjari")
    ]);
  } catch (_) {}

  ctx.clearRect(0, 0, W, H);

  // Surface background gradient
  const paper = ctx.createLinearGradient(0, 0, W, H);
  paper.addColorStop(0, pal.bgTop);
  paper.addColorStop(1, pal.bgBot);
  ctx.fillStyle = paper;
  ctx.fillRect(0, 0, W, H);

  const light = ctx.createRadialGradient(W * 0.82, H * 0.06, 40, W * 0.82, H * 0.06, W * 0.85);
  light.addColorStop(0, pal.glow);
  light.addColorStop(1, "rgba(255, 255, 255, 0)");
  ctx.fillStyle = light;
  ctx.fillRect(0, 0, W, H);

  // Subtle physical paper fiber grain
  const grain = getGrainPattern(ctx, pal.grainDot);
  if (grain) {
    ctx.fillStyle = grain;
    ctx.fillRect(0, 0, W, H);
  }

  // Style accents before text
  if (cardStyle === "memory") {
    ctx.strokeStyle = pal.hairline;
    ctx.lineWidth = 1.5;
    ctx.strokeRect(46, 46, W - 92, H - 92);
  }

  if (cardStyle === "note") {
    ctx.strokeStyle = pal.rule;
    ctx.lineWidth = 1;
    for (let ry = 290; ry <= H - 240; ry += 74) {
      ctx.beginPath();
      ctx.moveTo(110, ry);
      ctx.lineTo(W - 110, ry);
      ctx.stroke();
    }
    ctx.strokeStyle = pal.hairline;
    ctx.beginPath();
    ctx.moveTo(82, 230);
    ctx.lineTo(82, H - 225);
    ctx.stroke();
  }

  // Header metadata
  ctx.textBaseline = "alphabetic";
  if (cardStyle === "quiet" || cardStyle === "pause") {
    ctx.textAlign = "center";
    ctx.fillStyle = pal.muted;
    ctx.font = "400 28px Manjari";
    ctx.fillText(formatDate(currentDate), W / 2, 148);
  } else {
    ctx.textAlign = "left";
    ctx.fillStyle = pal.muted;
    ctx.font = "400 30px Manjari";
    ctx.fillText(formatDate(currentDate), 110, 150);

    ctx.textAlign = "right";
    ctx.fillStyle = pal.accent;
    ctx.font = "400 32px Chilanka";
    ctx.fillText(categoryName(entry.category), W - 110, 150);
  }

  ctx.strokeStyle = pal.hairline;
  ctx.lineWidth = 1;
  ctx.beginPath();
  if (cardStyle === "pause") {
    ctx.moveTo(W * 0.36, 188);
    ctx.lineTo(W * 0.64, 188);
  } else {
    ctx.moveTo(110, 188);
    ctx.lineTo(W - 110, 188);
  }
  ctx.stroke();

  // Body typography scaled smoothly to fit cleanly inside safe zone
  const measure = cardStyle === "flow" ? W - 260 : W - 220;
  let size = 56;
  let lineHeight = 90;
  ctx.font = "400 " + size + "px Chilanka";
  let lines = wrap(ctx, entry.text, measure);
  const available = H - 260 - 340;
  while (lines.length * lineHeight > available && size > 36) {
    size -= 4;
    lineHeight = Math.round(size * 1.58);
    ctx.font = "400 " + size + "px Chilanka";
    lines = wrap(ctx, entry.text, measure);
  }

  const centered = cardStyle === "quiet" || cardStyle === "pause";
  ctx.textAlign = centered ? "center" : "left";
  ctx.fillStyle = pal.ink;
  ctx.font = "400 " + size + "px Chilanka";

  const top = 300;
  const bottom = H - 250;
  const block = lines.length * lineHeight;
  let y = top + Math.max(0, Math.floor((bottom - top - block) / 2));

  const flowOffsets = [0, 34, -18, 20];
  lines.forEach((line, idx) => {
    if (line) {
      const dx = cardStyle === "flow" ? flowOffsets[idx % flowOffsets.length] : 0;
      const x = centered ? W / 2 : 110 + dx;
      ctx.fillText(line, x, y);
    }
    y += lineHeight;
  });

  // Footer rule & brand mark
  ctx.strokeStyle = pal.hairline;
  ctx.beginPath();
  if (cardStyle === "pause") {
    ctx.moveTo(W * 0.36, H - 196);
    ctx.lineTo(W * 0.64, H - 196);
  } else {
    ctx.moveTo(110, H - 196);
    ctx.lineTo(W - 110, H - 196);
  }
  ctx.stroke();

  ctx.textAlign = "left";
  ctx.fillStyle = pal.ink;
  ctx.font = "400 46px Chilanka";
  ctx.fillText("ചങ്ങായി", 110, H - 120);
  const wordmarkWidth = ctx.measureText("ചങ്ങായി").width;
  drawStoneMark(ctx, 110 + wordmarkWidth + 32, H - 134, pal);

  ctx.textAlign = "right";
  ctx.fillStyle = pal.muted;
  ctx.font = "400 26px Manjari";
  ctx.fillText("changayi.vercel.app", W - 110, H - 116);

  // Prepare Web Share file when supported
  shareFile = null;
  if (shareBtn) shareBtn.hidden = true;
  if (navigator.canShare && window.File) {
    try {
      const blob = await toBlob();
      if (blob) {
        const file = new File([blob], "changayi-" + currentDate + ".png", { type: "image/png" });
        if (navigator.canShare({ files: [file] })) {
          shareFile = file;
          if (shareBtn) shareBtn.hidden = false;
        }
      }
    } catch (_) {}
  }
}

export async function openCard(date, options = {}) {
  if (!byDate.has(date) || !dialog || !canvas) return;
  currentDate = date;
  cardSurface = SURFACES[options.surface] ? options.surface : currentSurface();
  cardStyle = VALID_STYLES.has(options.style) ? options.style : cardStyle;
  if (statusEl) statusEl.textContent = "";
  paintPickers();
  await draw();
  cueCardPress();
  if (typeof dialog.showModal === "function") {
    if (!dialog.open) dialog.showModal();
  } else {
    dialog.setAttribute("open", "");
  }
}

surfaceButtons.forEach((btn) => {
  btn.addEventListener("click", () => {
    const next = btn.dataset.cardModalSurface;
    if (!SURFACES[next] || next === cardSurface) return;
    cardSurface = next;
    paintPickers();
    cueCardPress();
    draw();
  });
});

styleButtons.forEach((btn) => {
  btn.addEventListener("click", () => {
    const next = btn.dataset.cardModalStyle;
    if (!VALID_STYLES.has(next) || next === cardStyle) return;
    cardStyle = next;
    paintPickers();
    cueCardPress();
    draw();
  });
});

if (dialog) {
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) dialog.close();
    if (event.target.closest("[data-close]")) dialog.close();
  });
}

if (downloadBtn) {
  downloadBtn.addEventListener("click", async () => {
    const blob = await toBlob();
    if (!blob || !currentDate) return;
    cueCardPress();
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "changayi-" + currentDate + "-" + cardSurface + ".png";
    document.body.appendChild(link);
    link.click();
    link.remove();
    if (statusEl) {
      statusEl.textContent = "ചിത്രം ഡൗൺലോഡ് ചെയ്തു.";
      window.setTimeout(() => {
        if (statusEl) statusEl.textContent = "";
      }, 2600);
    }
    window.setTimeout(() => URL.revokeObjectURL(url), 4000);
  });
}

if (shareBtn) {
  shareBtn.addEventListener("click", async () => {
    if (!shareFile) return;
    cueCardPress();
    try {
      await navigator.share({ files: [shareFile], title: "ചങ്ങായി" });
    } catch (_) {}
  });
}
