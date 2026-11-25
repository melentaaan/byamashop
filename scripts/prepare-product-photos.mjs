/**
 * Prépare les photos produits de la boutique (content/product-photos/*.jpg) pour le site :
 *  - détecte le produit sur le fond clair et le recadre au format 4:5, centré, avec de l'air ;
 *  - ramène le fond au blanc puis le teinte en rose très pâle (fusion « multiply »)
 *    pour que toutes les photos aient la même ambiance ;
 *  - écrit public/products/<nom>.webp (≤ 1000 px de large) et <nom>-thumb.webp (480 px).
 * Le produit lui-même n'est pas retouché (seul le fond est uniformisé).
 * Usage : node scripts/prepare-product-photos.mjs
 */
import { chromium } from 'playwright';
import { readFileSync, readdirSync, writeFileSync, mkdirSync } from 'node:fs';
import { join, resolve } from 'node:path';

const SRC = resolve('content/product-photos');
const OUT = resolve('public/products');
mkdirSync(OUT, { recursive: true });

const TINT = '#F8F1F5';
/** Réglages par photo : marge autour du produit, recadrage forcé, rapport largeur/hauteur. */
const OPTIONS = {
  'huile-de-parfum': { pad: 0.06 },
  'huile-de-parfum-hero': { from: 'huile-de-parfum', ratio: 6 / 7, pad: 0.02 },
  'savon-nila-fleur': { pad: 0.04 },
  // bandeau large de la page d'accueil : flacons à droite, place pour le texte à gauche
  // bandeau « Revendeurs » : pots à droite (le texte est à gauche sur fond sombre)
  'graisse-de-chameau-wide': { from: 'graisse-de-chameau', ratio: 16 / 9, pad: 0.05, focusX: 0.76 },
  // cartes « collections » : produit décalé à droite, le texte s'affiche en bas à gauche
  'graisse-de-chameau-collection': { from: 'graisse-de-chameau', ratio: 1.15, pad: 0.12, focusX: 0.68 },
  'huile-de-parfum-collection': { from: 'huile-de-parfum', ratio: 1.9, pad: 0.03, focusX: 0.78 },
  'thon-aguilla-collection': { from: 'thon-aguilla', ratio: 1.9, pad: 0.08, focusX: 0.8 },
  'huile-de-parfum-banner': { from: 'huile-de-parfum', ratio: 16 / 9, pad: 0.04, focusX: 0.74 },
};

const browser = await chromium.launch();
const page = await browser.newPage();
await page.setContent('<!doctype html><body></body>');

const files = readdirSync(SRC).filter((f) => f.endsWith('.jpg'));
const jobs = [...files.map((f) => f.replace(/\.jpg$/, '')), ...Object.keys(OPTIONS).filter((k) => OPTIONS[k].from)];

for (const name of jobs) {
  const opt = OPTIONS[name] ?? {};
  const srcName = opt.from ?? name;
  const dataUrl = 'data:image/jpeg;base64,' + readFileSync(join(SRC, srcName + '.jpg')).toString('base64');
  const result = await page.evaluate(async ({ dataUrl, opt, TINT }) => {
    const img = new Image();
    img.src = dataUrl;
    await img.decode();
    const W = img.naturalWidth, H = img.naturalHeight;
    const c = document.createElement('canvas');
    c.width = W; c.height = H;
    const ctx = c.getContext('2d', { willReadFrequently: true });
    ctx.drawImage(img, 0, 0);
    const data = ctx.getImageData(0, 0, W, H);
    const px = data.data;

    // couleur du fond : médiane des pixels clairs des bords (ignore les filets sombres)
    const border = [];
    const m = Math.round(Math.min(W, H) * 0.04);
    for (let x = m; x < W - m; x += 3) for (const y of [m, H - m - 1]) border.push((y * W + x) * 4);
    for (let y = m; y < H - m; y += 3) for (const x of [m, W - m - 1]) border.push((y * W + x) * 4);
    const light = border.filter((i) => px[i] + px[i + 1] + px[i + 2] > 600);
    const med = (k) => { const v = light.map((i) => px[i + k]).sort((a, b) => a - b); return v[Math.floor(v.length / 2)] ?? 250; };
    const bg = [med(0), med(1), med(2)];

    // boîte englobante du produit (écart au fond), en ignorant une fine marge (bords de capture)
    let x1 = W, y1 = H, x2 = 0, y2 = 0;
    for (let y = m; y < H - m; y += 2) {
      for (let x = m; x < W - m; x += 2) {
        const i = (y * W + x) * 4;
        const d = Math.max(Math.abs(px[i] - bg[0]), Math.abs(px[i + 1] - bg[1]), Math.abs(px[i + 2] - bg[2]));
        if (d > 42) { if (x < x1) x1 = x; if (x > x2) x2 = x; if (y < y1) y1 = y; if (y > y2) y2 = y; }
      }
    }
    if (x2 <= x1) { x1 = 0; y1 = 0; x2 = W; y2 = H; }

    // fond ramené au blanc, zone par zone : on estime la luminosité du fond sur une grille
    // (pixels clairs uniquement), on comble les zones couvertes par le produit, on lisse,
    // puis chaque pixel est divisé par le fond local. Corrige les fonds gris ou dégradés.
    const B = 32, gw = Math.ceil(W / B), gh = Math.ceil(H / B);
    let grid = Array.from({ length: gw * gh }, () => null);
    for (let gy = 0; gy < gh; gy++) for (let gx = 0; gx < gw; gx++) {
      const acc = [0, 0, 0];
      let found = false;
      for (let y = gy * B; y < Math.min(H, gy * B + B); y += 2) for (let x = gx * B; x < Math.min(W, gx * B + B); x += 2) {
        const i = (y * W + x) * 4;
        if (px[i] + px[i + 1] + px[i + 2] > 600 && Math.max(px[i], px[i + 1], px[i + 2]) - Math.min(px[i], px[i + 1], px[i + 2]) < 24) {
          found = true;
          for (let k = 0; k < 3; k++) acc[k] = Math.max(acc[k], px[i + k]);
        }
      }
      if (found) grid[gy * gw + gx] = acc;
    }
    for (let pass = 0; pass < gw + gh && grid.some((v) => !v); pass++) {
      const next = grid.slice();
      for (let gy = 0; gy < gh; gy++) for (let gx = 0; gx < gw; gx++) {
        if (grid[gy * gw + gx]) continue;
        const nb = [[1, 0], [-1, 0], [0, 1], [0, -1]].map(([dx, dy]) => grid[(gy + dy) * gw + gx + dx] && gx + dx >= 0 && gx + dx < gw && gy + dy >= 0 && gy + dy < gh ? grid[(gy + dy) * gw + gx + dx] : null).filter(Boolean);
        if (nb.length) next[gy * gw + gx] = [0, 1, 2].map((k) => nb.reduce((t, v) => t + v[k], 0) / nb.length);
      }
      grid = next;
    }
    grid = grid.map((v) => v ?? bg);
    for (let pass = 0; pass < 3; pass++) {
      grid = grid.map((_, idx) => {
        const gx = idx % gw, gy = Math.floor(idx / gw);
        const acc = [0, 0, 0]; let n = 0;
        for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
          const x = gx + dx, y = gy + dy;
          if (x < 0 || y < 0 || x >= gw || y >= gh) continue;
          const v = grid[y * gw + x]; for (let k = 0; k < 3; k++) acc[k] += v[k]; n++;
        }
        return acc.map((t) => t / n);
      });
    }
    const sample = (x, y, k) => {
      const fx = Math.min(gw - 1, Math.max(0, x / B - 0.5)), fy = Math.min(gh - 1, Math.max(0, y / B - 0.5));
      const x0 = Math.floor(fx), y0 = Math.floor(fy), x1 = Math.min(gw - 1, x0 + 1), y1 = Math.min(gh - 1, y0 + 1);
      const tx = fx - x0, ty = fy - y0;
      const g = (a, b) => grid[b * gw + a][k];
      return (g(x0, y0) * (1 - tx) + g(x1, y0) * tx) * (1 - ty) + (g(x0, y1) * (1 - tx) + g(x1, y1) * tx) * ty;
    };
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const i = (y * W + x) * 4;
      for (let k = 0; k < 3; k++) px[i + k] = Math.min(255, Math.round(px[i + k] * 255 / Math.max(sample(x, y, k), 1)));
      // finition : les gris très clairs et neutres résiduels deviennent blancs (fondu progressif 232→246)
      const lo = Math.min(px[i], px[i + 1], px[i + 2]), hi = Math.max(px[i], px[i + 1], px[i + 2]);
      if (lo > 232 && hi - lo < 14) {
        const t = Math.min(1, (lo - 232) / 14);
        for (let k = 0; k < 3; k++) px[i + k] = Math.round(px[i + k] + (255 - px[i + k]) * t);
      }
    }
    ctx.putImageData(data, 0, 0);

    // cadre au rapport voulu autour du produit
    const ratio = opt.ratio ?? 4 / 5;
    const pad = opt.pad ?? 0.14;
    let bw = (x2 - x1) * (1 + 2 * pad), bh = (y2 - y1) * (1 + 2 * pad);
    if (bw / bh > ratio) bh = bw / ratio; else bw = bh * ratio;
    // pas de zoom au-delà de la photo d'origine si elle suffit à remplir le cadre
    const cx = (x1 + x2) / 2, cy = (y1 + y2) / 2;
    const out = (outW) => {
      const outH = Math.round(outW / ratio);
      const o = document.createElement('canvas');
      o.width = outW; o.height = outH;
      const octx = o.getContext('2d');
      octx.fillStyle = TINT;
      octx.fillRect(0, 0, outW, outH);
      octx.globalCompositeOperation = 'multiply';
      const s = outW / bw;
      octx.imageSmoothingQuality = 'high';
      // la zone hors photo reste teintée (le fond blanc multiplié par la teinte donne la teinte)
      octx.fillStyle = '#fff';
      octx.drawImage(c, (bw * (opt.focusX ?? 0.5) - cx) * s, (bh / 2 - cy) * s, W * s, H * s);
      return o.toDataURL('image/webp', 0.86);
    };
    const fullW = Math.min(opt.ratio && opt.ratio > 1 ? 1600 : 1000, Math.round(bw));
    return { full: out(fullW), thumb: out(480), w: fullW, h: Math.round(fullW / ratio), bbox: [x1, y1, x2, y2], bg };
  }, { dataUrl, opt, TINT });

  writeFileSync(join(OUT, `${name}.webp`), Buffer.from(result.full.split(',')[1], 'base64'));
  writeFileSync(join(OUT, `${name}-thumb.webp`), Buffer.from(result.thumb.split(',')[1], 'base64'));
  console.log(name, `${result.w}×${result.h}`, 'produit', result.bbox.join(','), 'fond', result.bg.join(','));
}
// collage 2 × 2 (section « Notre maison ») à partir des vignettes préparées
{
  const tiles = ['graisse-de-chameau', 'huile-de-parfum', 'savon-nila-fleur', 'savon-hammam-beldi']
    .map((n) => 'data:image/webp;base64,' + readFileSync(join(OUT, `${n}-thumb.webp`)).toString('base64'));
  const dataUrl = await page.evaluate(async ({ tiles, TINT }) => {
    const c = document.createElement('canvas');
    c.width = 960; c.height = 1200;
    const ctx = c.getContext('2d');
    ctx.fillStyle = TINT;
    ctx.fillRect(0, 0, 960, 1200);
    const gap = 12;
    const w = (960 - gap) / 2, h = (1200 - gap) / 2;
    for (const [i, src] of tiles.entries()) {
      const img = new Image(); img.src = src; await img.decode();
      const x = (i % 2) * (w + gap), y = Math.floor(i / 2) * (h + gap);
      ctx.save();
      ctx.beginPath(); ctx.roundRect(x, y, w, h, 18); ctx.clip();
      const s = Math.max(w / img.width, h / img.height);
      ctx.drawImage(img, x + (w - img.width * s) / 2, y + (h - img.height * s) / 2, img.width * s, img.height * s);
      ctx.restore();
    }
    return c.toDataURL('image/webp', 0.86);
  }, { tiles, TINT: '#FFFFFF' });
  writeFileSync(join(OUT, 'collage-boutique.webp'), Buffer.from(dataUrl.split(',')[1], 'base64'));
  console.log('collage-boutique 960×1200');
}
await browser.close();
