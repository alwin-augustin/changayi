/**
 * Quiet 3D Stone Cairn (കല്ലുകൾ) vignette for the Reading Room.
 * Lazy-loads Three.js when scrolled near, syncs with the active material
 * surface, and settles a new matte pebble whenever an observation is saved.
 * If WebGL or network is unavailable, the inline SVG cairn remains visible.
 */
const THREE_CDN = "https://cdn.jsdelivr.net/npm/three@0.166.1/build/three.module.js";

const SURFACE_PALETTES = {
  paper: {
    hemiSky: 0xfcfaf4,
    hemiGround: 0xd8cebc,
    keyLight: 0xfff5e4,
    stones: [0x6e665a, 0x8a7e6e, 0xa6633b, 0x7c8a63, 0x5c554a, 0xb08b6a, 0x7d7467, 0x996d52, 0x697358],
    shadowOpacity: 0.14
  },
  clay: {
    hemiSky: 0xfbf4ec,
    hemiGround: 0xc9b09a,
    keyLight: 0xfff0dd,
    stones: [0x6b5a50, 0x8d7a6e, 0xa85d3b, 0x7a755f, 0x594a42, 0xb58669, 0x7f6e63, 0x945c42, 0x6e6a58],
    shadowOpacity: 0.16
  },
  cotton: {
    hemiSky: 0xfffffd,
    hemiGround: 0xe0d9c8,
    keyLight: 0xfffaf0,
    stones: [0x69645b, 0x878273, 0xc07a4b, 0x7c8a63, 0x57534b, 0xb59173, 0x7a7469, 0x9e6f52, 0x6e785d],
    shadowOpacity: 0.12
  },
  charcoal: {
    hemiSky: 0x756c60,
    hemiGround: 0x1e1b18,
    keyLight: 0xffe8cb,
    stones: [0x9a9183, 0xb7ac9b, 0xd49a6e, 0x8e997a, 0x80776b, 0xc4a487, 0xa89f90, 0xc78d65, 0x878f76],
    shadowOpacity: 0.34
  }
};

// Seeded organic river-stone specs (radiusX, radiusY, radiusZ, tiltX, tiltZ, offsetX, offsetZ, seed)
const STONE_SPECS = [
  { rx: 0.88, ry: 0.32, rz: 0.72, tx: 0.01, tz: -0.02, ox: 0.0, oz: 0.0, seed: 11 },
  { rx: 0.68, ry: 0.28, rz: 0.56, tx: -0.02, tz: 0.03, ox: 0.03, oz: -0.02, seed: 23 },
  { rx: 0.49, ry: 0.24, rz: 0.41, tx: 0.02, tz: -0.025, ox: -0.02, oz: 0.02, seed: 37 },
  { rx: 0.41, ry: 0.21, rz: 0.35, tx: -0.015, tz: 0.025, ox: 0.02, oz: 0.01, seed: 53 },
  { rx: 0.36, ry: 0.19, rz: 0.30, tx: 0.02, tz: -0.02, ox: -0.02, oz: -0.01, seed: 67 },
  { rx: 0.32, ry: 0.17, rz: 0.27, tx: -0.01, tz: 0.018, ox: 0.015, oz: 0.02, seed: 79 },
  { rx: 0.28, ry: 0.16, rz: 0.24, tx: 0.018, tz: -0.015, ox: -0.01, oz: 0.01, seed: 89 },
  { rx: 0.25, ry: 0.14, rz: 0.21, tx: -0.015, tz: 0.02, ox: 0.01, oz: -0.01, seed: 101 },
  { rx: 0.22, ry: 0.13, rz: 0.19, tx: 0.01, tz: -0.01, ox: 0.0, oz: 0.0, seed: 113 }
];

// Same easing curve as AppMotion.standard: Cubic(0.2, 0, 0, 1)
function easePaper(t) {
  const u = 1 - Math.max(0, Math.min(1, t));
  return 1 - u * u * u;
}

function makeRiverPebbleGeometry(THREE, spec) {
  const geo = new THREE.SphereGeometry(1, 32, 22);
  const pos = geo.attributes.position;
  const { rx, ry, rz, seed } = spec;

  for (let i = 0; i < pos.count; i++) {
    let x = pos.getX(i);
    let y = pos.getY(i);
    let z = pos.getZ(i);

    // Flatten top and bottom slightly so stones sit naturally on each other
    const flatY = Math.sign(y) * Math.pow(Math.abs(y), 0.84);
    // Gentle deterministic river-worn asymmetry
    const n1 = Math.sin(x * 2.4 + seed) * Math.cos(z * 2.1 - seed * 0.5) * 0.07;
    const n2 = Math.sin((x + z) * 3.1 + seed * 1.3) * 0.04;
    const radial = 1 + n1 + n2;

    x = x * rx * radial;
    y = flatY * ry * (1 + n2 * 0.35);
    z = z * rz * radial;

    pos.setXYZ(i, x, y, z);
  }

  geo.computeVertexNormals();
  return geo;
}

export async function initCairn3D({ container, canvas, initialSurface = "paper", baseCount = 3 }) {
  if (!container || !canvas) return null;

  let THREE;
  try {
    THREE = await import(THREE_CDN);
  } catch {
    return null;
  }

  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({
      canvas,
      alpha: true,
      antialias: true,
      powerPreference: "low-power"
    });
  } catch {
    return null;
  }

  const width = container.clientWidth || 200;
  const height = container.clientHeight || 220;
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(width, height, false);
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;

  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(32, width / height, 0.1, 30);
  camera.position.set(0, 1.45, 5.4);
  camera.lookAt(0, 0.65, 0);

  const pal0 = SURFACE_PALETTES[initialSurface] || SURFACE_PALETTES.paper;

  const hemi = new THREE.HemisphereLight(pal0.hemiSky, pal0.hemiGround, 1.35);
  scene.add(hemi);

  const keyLight = new THREE.DirectionalLight(pal0.keyLight, 1.45);
  keyLight.position.set(2.8, 5.2, 3.6);
  keyLight.castShadow = true;
  keyLight.shadow.mapSize.set(512, 512);
  keyLight.shadow.camera.near = 1;
  keyLight.shadow.camera.far = 12;
  keyLight.shadow.camera.left = -2;
  keyLight.shadow.camera.right = 2;
  keyLight.shadow.camera.top = 3;
  keyLight.shadow.camera.bottom = -1;
  keyLight.shadow.bias = -0.002;
  scene.add(keyLight);

  const rimLight = new THREE.DirectionalLight(pal0.hemiSky, 0.45);
  rimLight.position.set(-3, 2, -2);
  scene.add(rimLight);

  // Soft paper ground shadow plane
  const groundMat = new THREE.ShadowMaterial({ opacity: pal0.shadowOpacity });
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(6, 6), groundMat);
  ground.rotation.x = -Math.PI / 2;
  ground.position.y = 0;
  ground.receiveShadow = true;
  scene.add(ground);

  const cairnGroup = new THREE.Group();
  scene.add(cairnGroup);

  const stones = [];
  let targetCount = Math.max(1, Math.min(baseCount, STONE_SPECS.length));
  let currentSurface = initialSurface;

  function computeRestY(index) {
    let y = 0;
    for (let i = 0; i < index; i++) {
      y += STONE_SPECS[i].ry * 1.72;
    }
    return y + STONE_SPECS[index].ry * 0.92;
  }

  for (let i = 0; i < STONE_SPECS.length; i++) {
    const spec = STONE_SPECS[i];
    const geo = makeRiverPebbleGeometry(THREE, spec);
    const mat = new THREE.MeshStandardMaterial({
      color: pal0.stones[i % pal0.stones.length],
      roughness: 0.9,
      metalness: 0.02,
      transparent: true,
      opacity: i < targetCount ? 1 : 0
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    const restY = computeRestY(i);
    mesh.position.set(spec.ox, restY, spec.oz);
    mesh.rotation.set(spec.tx, (spec.seed % 7) * 0.4, spec.tz);
    mesh.visible = i < targetCount;
    cairnGroup.add(mesh);

    stones.push({
      mesh,
      mat,
      restY,
      animProgress: i < targetCount ? 1 : 0,
      animDir: 0, // 1 = settling down, -1 = lifting away, 0 = idle
      startTime: 0
    });
  }

  let pointerX = 0;
  let pointerY = 0;
  let rotY = -0.18;
  let rotX = 0.04;
  let needsRender = true;
  let rafId = null;

  function onPointerMove(e) {
    const rect = container.getBoundingClientRect();
    const cx = rect.left + rect.width / 2;
    const cy = rect.top + rect.height / 2;
    pointerX = Math.max(-1, Math.min(1, (e.clientX - cx) / Math.max(rect.width * 1.4, 240)));
    pointerY = Math.max(-1, Math.min(1, (e.clientY - cy) / Math.max(rect.height * 1.4, 240)));
    scheduleFrame();
  }

  window.addEventListener("pointermove", onPointerMove, { passive: true });

  const resizeObserver = new ResizeObserver(() => {
    const w = container.clientWidth || 200;
    const h = container.clientHeight || 220;
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    renderer.setSize(w, h, false);
    scheduleFrame();
  });
  resizeObserver.observe(container);

  function frame(now) {
    rafId = null;
    let keepRunning = false;

    // Gentle damped parallax (±6° yaw, ±3° pitch — never spinning)
    const goalRotY = -0.18 + pointerX * 0.14;
    const goalRotX = 0.04 + pointerY * 0.06;
    rotY += (goalRotY - rotY) * 0.08;
    rotX += (goalRotX - rotX) * 0.08;
    cairnGroup.rotation.y = rotY;
    cairnGroup.rotation.x = rotX;
    if (Math.abs(goalRotY - rotY) > 0.0005 || Math.abs(goalRotX - rotX) > 0.0005) {
      keepRunning = true;
    }

    // Keep camera gently centered as stones grow
    const stackTop = computeRestY(Math.max(0, targetCount - 1));
    const goalCamY = 1.2 + stackTop * 0.36;
    camera.position.y += (goalCamY - camera.position.y) * 0.07;
    camera.lookAt(0, 0.45 + stackTop * 0.34, 0);
    if (Math.abs(goalCamY - camera.position.y) > 0.001) {
      keepRunning = true;
    }

    // Animate settling/removing stones over AppMotion.drift (900ms, zero bounce)
    const duration = 900;
    for (const s of stones) {
      if (s.animDir !== 0) {
        const elapsed = now - s.startTime;
        const raw = Math.min(1, elapsed / duration);
        const t = easePaper(raw);
        if (s.animDir === 1) {
          s.animProgress = t;
          s.mesh.position.y = s.restY + (1 - t) * 0.95;
          s.mat.opacity = Math.min(1, t * 1.4);
          s.mesh.visible = true;
        } else {
          s.animProgress = 1 - t;
          s.mesh.position.y = s.restY + t * 0.55;
          s.mat.opacity = Math.max(0, 1 - t);
          if (raw >= 1) s.mesh.visible = false;
        }
        if (raw >= 1) {
          s.animDir = 0;
        } else {
          keepRunning = true;
        }
      }
    }

    renderer.render(scene, camera);

    if (keepRunning || needsRender) {
      needsRender = false;
      if (keepRunning) {
        rafId = requestAnimationFrame(frame);
      }
    }
  }

  function scheduleFrame() {
    needsRender = true;
    if (rafId === null) {
      rafId = requestAnimationFrame(frame);
    }
  }

  // First render immediately, then reveal canvas over SVG fallback
  renderer.render(scene, camera);
  canvas.classList.add("is-ready");

  return {
    setCount(count) {
      const clamped = Math.max(1, Math.min(count, STONE_SPECS.length));
      if (clamped === targetCount) return;
      const now = performance.now();
      for (let i = 0; i < stones.length; i++) {
        const s = stones[i];
        const shouldExist = i < clamped;
        if (shouldExist && (!s.mesh.visible || s.animDir === -1)) {
          s.animDir = 1;
          s.startTime = now;
          s.mesh.visible = true;
        } else if (!shouldExist && (s.mesh.visible || s.animDir === 1)) {
          s.animDir = -1;
          s.startTime = now;
        }
      }
      targetCount = clamped;
      scheduleFrame();
    },
    setSurface(surface) {
      if (surface === currentSurface || !SURFACE_PALETTES[surface]) return;
      currentSurface = surface;
      const pal = SURFACE_PALETTES[surface];
      hemi.color.setHex(pal.hemiSky);
      hemi.groundColor.setHex(pal.hemiGround);
      keyLight.color.setHex(pal.keyLight);
      rimLight.color.setHex(pal.hemiSky);
      groundMat.opacity = pal.shadowOpacity;
      stones.forEach((s, i) => {
        s.mat.color.setHex(pal.stones[i % pal.stones.length]);
      });
      scheduleFrame();
    },
    destroy() {
      if (rafId !== null) cancelAnimationFrame(rafId);
      window.removeEventListener("pointermove", onPointerMove);
      resizeObserver.disconnect();
      stones.forEach((s) => {
        s.mesh.geometry.dispose();
        s.mat.dispose();
      });
      ground.geometry.dispose();
      groundMat.dispose();
      renderer.dispose();
    }
  };
}
