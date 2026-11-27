import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { shopProducts } from '../../src/data/shop/catalog';

const priceOf = (slug: string) => {
  const p = shopProducts.find((x) => x.slug === slug)!;
  return Object.fromEntries(p.variants.map((v) => [v.option1 ?? '-', v.price_override ?? p.price]));
};

describe('catalogue de la boutique', () => {
  it('reprend les prix communiqués le 27/11/2026', () => {
    expect(priceOf('huile-de-parfum-roll-on')).toEqual({ 'À l’unité': 1500, 'Douzaine (12 flacons)': 13500 });
    expect(priceOf('graisse-de-chameau')).toEqual({ 'À l’unité': 2000, 'Douzaine (12 pots)': 20000 });
    expect(priceOf('savon-hammam-beldi')).toEqual({ 'Sac de 5 kg': 6000, 'Sac de 20 kg': 20000 });
    expect(priceOf('savon-nila-fleur')).toEqual({ 'À l’unité': 1500, 'Douzaine (12 savons)': 11000 });
    expect(priceOf('thon-aguilla-huile-vegetale')).toEqual({ 'Lot de 3 boîtes': 1500, 'Lot de 6 boîtes': 2500, 'Douzaine (12 boîtes)': 4800 });
    expect(priceOf('fromage-les-enfants-96-portions')).toEqual({ '-': 8500 });
  });
  it('prix de base = format le moins cher ; pas de contenu de démonstration', () => {
    for (const p of shopProducts) {
      expect(p.price).toBe(Math.min(...p.variants.map((v) => v.price_override ?? p.price)));
      expect(p.is_demo).toBe(false);
    }
  });
  it('chaque photo existe dans public/', () => {
    for (const p of shopProducts) for (const im of p.images) {
      expect(existsSync(join('public', im.url)), im.url).toBe(true);
      expect(existsSync(join('public', im.thumb_url!)), im.thumb_url!).toBe(true);
    }
  });
});
