/**
 * Changayi — mood-adaptive ambient soundscape & tactile micro-foley.
 *
 * Pure Web Audio synthesis: zero external audio downloads, zero tracking.
 * Sound stays muted by default; turning it on adapts smoothly to the active
 * seasonal mood (പുലരി, രാവിലെ, വെയിൽ, മഴ, സന്ധ്യ, രാത്രി) and adds
 * whisper-quiet paper, stone, and surface cues as you read.
 */
const KEY = "changayi-sound";

export const MOOD_AUDIO_NAMES = {
  dawn: "പുലരി",
  morning: "രാവിലെ",
  gold: "വെയിൽ",
  rain: "മഴ",
  dusk: "സന്ധ്യ",
  night: "രാത്രി"
};

const MOOD_PROFILES = {
  dawn: {
    roomFreq: 560,
    roomGain: 0.24,
    breezeFreq: 720,
    breezeQ: 1.1,
    breezeGain: 0.06,
    rainGain: 0.01,
    droneFreq1: 146.83, // D3
    droneFreq2: 220.0,  // A3
    droneGain: 0.024,
    detailMinMs: 5200,
    detailMaxMs: 9800
  },
  morning: {
    roomFreq: 680,
    roomGain: 0.20,
    breezeFreq: 960,
    breezeQ: 1.3,
    breezeGain: 0.11,
    rainGain: 0.015,
    droneFreq1: 164.81, // E3
    droneFreq2: 246.94, // B3
    droneGain: 0.022,
    detailMinMs: 4800,
    detailMaxMs: 9200
  },
  gold: {
    roomFreq: 760,
    roomGain: 0.18,
    breezeFreq: 1120,
    breezeQ: 1.5,
    breezeGain: 0.09,
    rainGain: 0.012,
    droneFreq1: 146.83, // D3
    droneFreq2: 220.0,  // A3
    droneGain: 0.028,
    detailMinMs: 6200,
    detailMaxMs: 11500
  },
  rain: {
    roomFreq: 1180,
    roomGain: 0.44,
    breezeFreq: 2450,
    breezeQ: 0.7,
    breezeGain: 0.09,
    rainGain: 0.085,
    droneFreq1: 130.81, // C3
    droneFreq2: 196.0,  // G3
    droneGain: 0.012,
    detailMinMs: 280,
    detailMaxMs: 880
  },
  dusk: {
    roomFreq: 520,
    roomGain: 0.22,
    breezeFreq: 640,
    breezeQ: 1.2,
    breezeGain: 0.075,
    rainGain: 0.01,
    droneFreq1: 138.59, // C#3
    droneFreq2: 207.65, // G#3
    droneGain: 0.026,
    detailMinMs: 5600,
    detailMaxMs: 10500
  },
  night: {
    roomFreq: 360,
    roomGain: 0.19,
    breezeFreq: 480,
    breezeQ: 1.0,
    breezeGain: 0.04,
    rainGain: 0.006,
    droneFreq1: 110.0, // A2
    droneFreq2: 164.81, // E3
    droneGain: 0.018,
    detailMinMs: 1400,
    detailMaxMs: 3200
  }
};

let context = null;
let master = null;
let dryBus = null;
let reverbSend = null;
let brownBuffer = null;
let pinkBuffer = null;
let rig = null;
let activeNodes = [];
let detailTimer = null;
let lastThunderAt = 0;
let playing = false;
let button = null;
let statusLabel = null;
let activeMood = document.documentElement.getAttribute("data-mood") || "dawn";

function persist() {
  try {
    localStorage.setItem(KEY, playing ? "1" : "0");
  } catch (_) {}
}

export function isSoundPlaying() {
  return playing;
}

export function paintSoundControl() {
  if (!button) return;
  const moodLabel = MOOD_AUDIO_NAMES[activeMood] || "ശബ്ദം";
  button.setAttribute("aria-pressed", String(playing));
  button.setAttribute(
    "aria-label",
    playing
      ? moodLabel + " അന്തരീക്ഷ ശബ്ദം ഓൺ ആണ് — ഓഫ് ചെയ്യൂ"
      : "അന്തരീക്ഷ ശബ്ദം ഓൺ ചെയ്യൂ"
  );
  if (statusLabel) {
    statusLabel.textContent = playing ? moodLabel : "ശബ്ദം";
  }
}

function createNoiseBuffers(ctx) {
  const seconds = 4;
  const length = Math.floor(ctx.sampleRate * seconds);

  // Soft brown-weighted noise for distant rain and warm room tone.
  const bBuf = ctx.createBuffer(2, length, ctx.sampleRate);
  for (let ch = 0; ch < 2; ch++) {
    const out = bBuf.getChannelData(ch);
    let last = 0;
    for (let i = 0; i < length; i++) {
      last = (last + (Math.random() * 2 - 1) * 0.055) * 0.994;
      out[i] = last * 5.2;
    }
  }

  // Soft Paul Kellet pink-noise approximation for leaf breeze & paper fiber foley.
  const pBuf = ctx.createBuffer(2, length, ctx.sampleRate);
  for (let ch = 0; ch < 2; ch++) {
    const out = pBuf.getChannelData(ch);
    let b0 = 0, b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0;
    for (let i = 0; i < length; i++) {
      const white = Math.random() * 2 - 1;
      b0 = 0.99886 * b0 + white * 0.0555179;
      b1 = 0.99332 * b1 + white * 0.0750759;
      b2 = 0.96900 * b2 + white * 0.1538520;
      b3 = 0.86650 * b3 + white * 0.3104856;
      b4 = 0.55000 * b4 + white * 0.5329522;
      b5 = -0.7616 * b5 - white * 0.0168980;
      out[i] = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.08;
      b6 = white * 0.115926;
    }
  }

  brownBuffer = bBuf;
  pinkBuffer = pBuf;
}

function buildSpatialBus(ctx) {
  const compressor = ctx.createDynamicsCompressor();
  compressor.threshold.value = -16;
  compressor.knee.value = 18;
  compressor.ratio.value = 3;
  compressor.attack.value = 0.02;
  compressor.release.value = 0.25;
  compressor.connect(ctx.destination);

  master = ctx.createGain();
  master.gain.value = 0;
  master.connect(compressor);

  dryBus = ctx.createGain();
  dryBus.gain.value = 1;
  dryBus.connect(master);

  // Subtle verandah stereo diffusion tail for drops, flutes, and stone settles.
  reverbSend = ctx.createGain();
  reverbSend.gain.value = 0.38;

  const delayL = ctx.createDelay(0.6);
  const delayR = ctx.createDelay(0.6);
  delayL.delayTime.value = 0.19;
  delayR.delayTime.value = 0.27;

  const dampL = ctx.createBiquadFilter();
  const dampR = ctx.createBiquadFilter();
  dampL.type = "lowpass";
  dampR.type = "lowpass";
  dampL.frequency.value = 1350;
  dampR.frequency.value = 1200;

  const fbL = ctx.createGain();
  const fbR = ctx.createGain();
  fbL.gain.value = 0.25;
  fbR.gain.value = 0.25;

  const merger = ctx.createChannelMerger(2);
  const wetReturn = ctx.createGain();
  wetReturn.gain.value = 0.48;

  reverbSend.connect(delayL);
  reverbSend.connect(delayR);

  delayL.connect(dampL);
  dampL.connect(fbR);
  fbR.connect(delayR);
  dampL.connect(merger, 0, 0);

  delayR.connect(dampR);
  dampR.connect(fbL);
  fbL.connect(delayL);
  dampR.connect(merger, 0, 1);

  merger.connect(wetReturn);
  wetReturn.connect(master);

  return [compressor, dampL, dampR, delayL, delayR, fbL, fbR, wetReturn, dryBus, reverbSend];
}

function buildBeds(ctx, initialMood) {
  const p = MOOD_PROFILES[initialMood] || MOOD_PROFILES.dawn;
  const created = [];

  // 1. Warm room / distant rain bed (brown noise)
  const roomSrc = ctx.createBufferSource();
  roomSrc.buffer = brownBuffer;
  roomSrc.loop = true;
  const roomFilter = ctx.createBiquadFilter();
  roomFilter.type = "lowpass";
  roomFilter.frequency.value = p.roomFreq;
  const roomGain = ctx.createGain();
  roomGain.gain.value = p.roomGain;
  roomSrc.connect(roomFilter);
  roomFilter.connect(roomGain);
  roomGain.connect(dryBus);
  roomSrc.start(0);
  created.push(roomSrc);

  // 2. Leaf breeze bed (pink noise + slow modulated filter)
  const breezeSrc = ctx.createBufferSource();
  breezeSrc.buffer = pinkBuffer;
  breezeSrc.loop = true;
  const breezeFilter = ctx.createBiquadFilter();
  breezeFilter.type = "bandpass";
  breezeFilter.frequency.value = p.breezeFreq;
  breezeFilter.Q.value = p.breezeQ;
  const breezeGain = ctx.createGain();
  breezeGain.gain.value = p.breezeGain;
  const breezeLfo = ctx.createOscillator();
  breezeLfo.frequency.value = 0.075;
  const breezeDepth = ctx.createGain();
  breezeDepth.gain.value = 180;
  breezeLfo.connect(breezeDepth);
  breezeDepth.connect(breezeFilter.frequency);
  breezeSrc.connect(breezeFilter);
  breezeFilter.connect(breezeGain);
  breezeGain.connect(dryBus);
  breezeSrc.start(0);
  breezeLfo.start(0);
  created.push(breezeSrc, breezeLfo);

  // 3. Fine surface rain sheen (high bandpass)
  const rainSrc = ctx.createBufferSource();
  rainSrc.buffer = pinkBuffer;
  rainSrc.loop = true;
  const rainFilter = ctx.createBiquadFilter();
  rainFilter.type = "bandpass";
  rainFilter.frequency.value = 2600;
  rainFilter.Q.value = 0.55;
  const rainGain = ctx.createGain();
  rainGain.gain.value = p.rainGain;
  rainSrc.connect(rainFilter);
  rainFilter.connect(rainGain);
  rainGain.connect(dryBus);
  rainSrc.start(0);
  created.push(rainSrc);

  // 4. Slow organic room resonance (damped open-fifth oscillators)
  const droneOsc1 = ctx.createOscillator();
  const droneOsc2 = ctx.createOscillator();
  droneOsc1.type = "sine";
  droneOsc2.type = "triangle";
  droneOsc1.frequency.value = p.droneFreq1;
  droneOsc2.frequency.value = p.droneFreq2;
  const droneFilter = ctx.createBiquadFilter();
  droneFilter.type = "lowpass";
  droneFilter.frequency.value = 340;
  const droneGain = ctx.createGain();
  droneGain.gain.value = p.droneGain;
  droneOsc1.connect(droneFilter);
  droneOsc2.connect(droneFilter);
  droneFilter.connect(droneGain);
  droneGain.connect(dryBus);
  droneGain.connect(reverbSend);
  droneOsc1.start(0);
  droneOsc2.start(0);
  created.push(droneOsc1, droneOsc2);

  // 5. Slow breathing amplitude sway on master
  const swayLfo = ctx.createOscillator();
  swayLfo.frequency.value = 0.048;
  const swayDepth = ctx.createGain();
  swayDepth.gain.value = 0.032;
  swayLfo.connect(swayDepth);
  swayDepth.connect(master.gain);
  swayLfo.start(0);
  created.push(swayLfo);

  activeNodes.push(...created);
  rig = {
    roomFilter,
    roomGain,
    breezeFilter,
    breezeGain,
    rainGain,
    droneOsc1,
    droneOsc2,
    droneGain
  };
}

function applyMoodProfile(moodKey) {
  if (!playing || !context || !rig) return;
  const p = MOOD_PROFILES[moodKey] || MOOD_PROFILES.dawn;
  const t = context.currentTime;
  const tau = 0.55; // Smooth ~1.6s natural settle across moods
  rig.roomFilter.frequency.setTargetAtTime(p.roomFreq, t, tau);
  rig.roomGain.gain.setTargetAtTime(p.roomGain, t, tau);
  rig.breezeFilter.frequency.setTargetAtTime(p.breezeFreq, t, tau);
  rig.breezeFilter.Q.setTargetAtTime(p.breezeQ, t, tau);
  rig.breezeGain.gain.setTargetAtTime(p.breezeGain, t, tau);
  rig.rainGain.gain.setTargetAtTime(p.rainGain, t, tau);
  rig.droneOsc1.frequency.setTargetAtTime(p.droneFreq1, t, tau);
  rig.droneOsc2.frequency.setTargetAtTime(p.droneFreq2, t, tau);
  rig.droneGain.gain.setTargetAtTime(p.droneGain, t, tau);
}

/* ---------- Seasonal generative details (soft one-shots) ---------- */

function connectPanned(ctx, node, panValue, sendWet = true) {
  if (typeof ctx.createStereoPanner === "function") {
    const pan = ctx.createStereoPanner();
    pan.pan.value = Math.max(-0.85, Math.min(0.85, panValue));
    node.connect(pan);
    pan.connect(dryBus);
    if (sendWet) pan.connect(reverbSend);
  } else {
    node.connect(dryBus);
    if (sendWet) node.connect(reverbSend);
  }
}

function spawnRainDrop(ctx) {
  const now = ctx.currentTime;
  const base = 360 + Math.random() * 680;
  const osc = ctx.createOscillator();
  const gain = ctx.createGain();
  osc.type = "sine";
  osc.frequency.setValueAtTime(base, now);
  osc.frequency.exponentialRampToValueAtTime(base * 1.48, now + 0.045);

  const vol = 0.015 + Math.random() * 0.028;
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.linearRampToValueAtTime(vol, now + 0.006);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.09);

  osc.connect(gain);
  connectPanned(ctx, gain, (Math.random() - 0.5) * 1.4, true);
  osc.start(now);
  osc.stop(now + 0.11);
}

function spawnDistantThunder(ctx) {
  const now = ctx.currentTime;
  const src = ctx.createBufferSource();
  src.buffer = brownBuffer;
  const lp = ctx.createBiquadFilter();
  lp.type = "lowpass";
  lp.frequency.setValueAtTime(92, now);
  lp.frequency.linearRampToValueAtTime(58, now + 5.5);

  const gain = ctx.createGain();
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.linearRampToValueAtTime(0.11, now + 1.1);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + 6.4);

  src.connect(lp);
  lp.connect(gain);
  connectPanned(ctx, gain, (Math.random() - 0.5) * 0.6, true);
  src.start(now, Math.random() * 1.5, 6.5);
}

function spawnFluteBreath(ctx, notes, maxGain, dur = 3.2) {
  const now = ctx.currentTime;
  const freq = notes[Math.floor(Math.random() * notes.length)];
  const osc = ctx.createOscillator();
  const harmonic = ctx.createOscillator();
  osc.type = "sine";
  harmonic.type = "sine";
  osc.frequency.setValueAtTime(freq * 0.988, now);
  osc.frequency.linearRampToValueAtTime(freq, now + 0.35);
  harmonic.frequency.setValueAtTime(freq * 2, now);

  const hGain = ctx.createGain();
  hGain.gain.value = 0.16;

  const env = ctx.createGain();
  env.gain.setValueAtTime(0.0001, now);
  env.gain.linearRampToValueAtTime(maxGain, now + 0.85);
  env.gain.exponentialRampToValueAtTime(0.0001, now + dur);

  osc.connect(env);
  harmonic.connect(hGain);
  hGain.connect(env);
  connectPanned(ctx, env, (Math.random() - 0.5) * 1.1, true);

  osc.start(now);
  harmonic.start(now);
  osc.stop(now + dur + 0.1);
  harmonic.stop(now + dur + 0.1);
}

function spawnNightCricketPulse(ctx) {
  const now = ctx.currentTime;
  const pulses = 2 + Math.floor(Math.random() * 3);
  const baseFreq = 3780 + Math.random() * 320;
  const pan = (Math.random() > 0.5 ? 1 : -1) * (0.35 + Math.random() * 0.45);

  const osc = ctx.createOscillator();
  osc.type = "sine";
  osc.frequency.value = baseFreq;

  const lp = ctx.createBiquadFilter();
  lp.type = "lowpass";
  lp.frequency.value = 4400;

  const env = ctx.createGain();
  env.gain.setValueAtTime(0.0001, now);

  let cursor = now;
  for (let i = 0; i < pulses; i++) {
    env.gain.linearRampToValueAtTime(0.011, cursor + 0.04);
    env.gain.exponentialRampToValueAtTime(0.0004, cursor + 0.14);
    cursor += 0.22;
  }

  osc.connect(lp);
  lp.connect(env);
  connectPanned(ctx, env, pan, true);
  osc.start(now);
  osc.stop(cursor + 0.05);
}

function triggerDetailForMood(ctx, moodKey) {
  if (moodKey === "rain") {
    spawnRainDrop(ctx);
    if (Math.random() < 0.35) {
      window.setTimeout(() => {
        if (playing && context) spawnRainDrop(context);
      }, 90 + Math.random() * 160);
    }
    const elapsedSinceThunder = Date.now() - lastThunderAt;
    if (elapsedSinceThunder > 19000 && Math.random() < 0.08) {
      lastThunderAt = Date.now();
      spawnDistantThunder(ctx);
    }
    return;
  }
  if (moodKey === "dawn") {
    spawnFluteBreath(ctx, [293.66, 329.63, 440.0, 587.33], 0.028, 3.0);
    return;
  }
  if (moodKey === "morning") {
    spawnFluteBreath(ctx, [329.63, 392.0, 493.88, 659.25], 0.022, 2.8);
    return;
  }
  if (moodKey === "gold") {
    spawnFluteBreath(ctx, [220.0, 293.66, 369.99, 440.0], 0.020, 3.6);
    return;
  }
  if (moodKey === "dusk") {
    spawnFluteBreath(ctx, [207.65, 277.18, 329.63, 415.30], 0.026, 4.0);
    return;
  }
  if (moodKey === "night") {
    spawnNightCricketPulse(ctx);
  }
}

function scheduleNextDetail() {
  window.clearTimeout(detailTimer);
  if (!playing || !context) return;
  const p = MOOD_PROFILES[activeMood] || MOOD_PROFILES.dawn;
  const wait = p.detailMinMs + Math.random() * (p.detailMaxMs - p.detailMinMs);
  detailTimer = window.setTimeout(() => {
    if (!playing || !context) return;
    triggerDetailForMood(context, activeMood);
    scheduleNextDetail();
  }, wait);
}

/* ---------- Public lifecycle ---------- */

export function setAudioMood(moodKey) {
  if (!MOOD_PROFILES[moodKey]) return;
  activeMood = moodKey;
  paintSoundControl();
  if (playing) {
    applyMoodProfile(moodKey);
    scheduleNextDetail();
  }
}

export async function start() {
  if (playing) return;
  try {
    context = context || new (window.AudioContext || window.webkitAudioContext)();
    if (context.state === "suspended") await context.resume();
    if (!brownBuffer || !pinkBuffer) createNoiseBuffers(context);

    buildSpatialBus(context);
    buildBeds(context, activeMood);
    master.gain.setTargetAtTime(0.24, context.currentTime, 0.85);
    playing = true;
    lastThunderAt = Date.now() - 8000;
    scheduleNextDetail();
  } catch (_) {
    playing = false;
  }
  paintSoundControl();
  persist();
}

export function stop() {
  playing = false;
  window.clearTimeout(detailTimer);
  detailTimer = null;
  paintSoundControl();
  persist();
  if (!context || !master) return;
  const stoppingMaster = master;
  stoppingMaster.gain.setTargetAtTime(0, context.currentTime, 0.18);
  const toStop = activeNodes;
  activeNodes = [];
  rig = null;
  master = null;
  dryBus = null;
  reverbSend = null;
  window.setTimeout(() => {
    toStop.forEach((node) => {
      try {
        node.stop();
      } catch (_) {}
    });
    try {
      stoppingMaster.disconnect();
    } catch (_) {}
  }, 750);
}

export function toggle() {
  if (playing) stop();
  else start();
}

/* ---------- Tactile Web Micro-Foley (only when audio is active) ---------- */

export function cuePageTurn() {
  if (!playing || !context || !dryBus || !pinkBuffer) return;
  const now = context.currentTime;
  const src = context.createBufferSource();
  src.buffer = pinkBuffer;
  const bp = context.createBiquadFilter();
  bp.type = "bandpass";
  bp.Q.value = 1.4;
  bp.frequency.setValueAtTime(1650, now);
  bp.frequency.exponentialRampToValueAtTime(760, now + 0.11);

  const gain = context.createGain();
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.linearRampToValueAtTime(0.11, now + 0.018);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.12);

  src.connect(bp);
  bp.connect(gain);
  gain.connect(dryBus);
  src.start(now, Math.random() * 1.2, 0.14);
}

export function cueStoneSettle(added = true) {
  if (!playing || !context || !dryBus) return;
  const now = context.currentTime;
  const body = context.createOscillator();
  const bodyGain = context.createGain();
  body.type = "sine";
  body.frequency.setValueAtTime(added ? 780 : 540, now);
  body.frequency.exponentialRampToValueAtTime(added ? 360 : 310, now + 0.036);
  bodyGain.gain.setValueAtTime(0.0001, now);
  bodyGain.gain.linearRampToValueAtTime(0.11, now + 0.004);
  bodyGain.gain.exponentialRampToValueAtTime(0.0001, now + 0.085);

  body.connect(bodyGain);
  bodyGain.connect(dryBus);
  if (reverbSend) bodyGain.connect(reverbSend);
  body.start(now);
  body.stop(now + 0.1);

  if (added && pinkBuffer) {
    const tap = context.createBufferSource();
    tap.buffer = pinkBuffer;
    const hp = context.createBiquadFilter();
    hp.type = "bandpass";
    hp.frequency.value = 2100;
    hp.Q.value = 2.0;
    const tapGain = context.createGain();
    tapGain.gain.setValueAtTime(0.08, now);
    tapGain.gain.exponentialRampToValueAtTime(0.0001, now + 0.025);
    tap.connect(hp);
    hp.connect(tapGain);
    tapGain.connect(dryBus);
    tap.start(now, Math.random(), 0.03);
  }
}

export function cueSurfaceTouch(surface = "paper") {
  if (!playing || !context || !dryBus || !pinkBuffer) return;
  const freqMap = { cotton: 1200, paper: 880, clay: 620, charcoal: 420 };
  const now = context.currentTime;
  const src = context.createBufferSource();
  src.buffer = pinkBuffer;
  const bp = context.createBiquadFilter();
  bp.type = "bandpass";
  bp.frequency.value = freqMap[surface] || 880;
  bp.Q.value = 1.6;
  const gain = context.createGain();
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.linearRampToValueAtTime(0.075, now + 0.008);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.055);
  src.connect(bp);
  bp.connect(gain);
  gain.connect(dryBus);
  src.start(now, Math.random(), 0.07);
}

export function cueCardPress() {
  if (!playing || !context || !dryBus) return;
  const now = context.currentTime;
  const osc = context.createOscillator();
  const gain = context.createGain();
  osc.type = "sine";
  osc.frequency.setValueAtTime(145, now);
  osc.frequency.exponentialRampToValueAtTime(72, now + 0.045);
  gain.gain.setValueAtTime(0.0001, now);
  gain.gain.linearRampToValueAtTime(0.12, now + 0.005);
  gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.08);
  osc.connect(gain);
  gain.connect(dryBus);
  if (reverbSend) gain.connect(reverbSend);
  osc.start(now);
  osc.stop(now + 0.1);
}

export function initSound(buttonEl) {
  button = buttonEl;
  if (!button) return;
  activeMood = document.documentElement.getAttribute("data-mood") || activeMood;
  statusLabel = button.querySelector("[data-sound-label]");
  paintSoundControl();
  button.addEventListener("click", toggle);

  document.addEventListener("changayi:mood", (event) => {
    if (event.detail && event.detail.mood) setAudioMood(event.detail.mood);
  });

  let wanted = false;
  try {
    wanted = localStorage.getItem(KEY) === "1";
  } catch (_) {}
  if (!wanted) return;

  // Wait for one genuine reader gesture before resuming Web Audio.
  const resume = () => {
    window.removeEventListener("pointerdown", resume, true);
    window.removeEventListener("keydown", resume, true);
    start();
  };
  window.addEventListener("pointerdown", resume, true);
  window.addEventListener("keydown", resume, true);
}
