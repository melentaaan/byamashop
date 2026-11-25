/**
 * Génère, à partir des catalogues et des modèles de pages légales (content/legal) :
 *  - supabase/seed.sql : catalogue de la boutique (src/data/shop, prix provisoires, is_demo) ;
 *  - tests/db/fixture-seed.sql : catalogue illustré (src/data/demo), jeu d'essai des tests base de données ;
 *  - supabase/installation-complete.sql : migrations + seed.sql.
 * Usage : npm run seed:generate
 */
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { demoCategories, demoCollections, demoProducts } from '../src/data/demo/catalog';
import { shopCategories, shopCollections, shopProducts } from '../src/data/shop/catalog';
import type { Category, Collection, ProductWithRelations } from '../src/lib/types';
import { defaultSettings, defaultZones } from '../src/data/demo/settings';

const q = (v: unknown): string => {
  if (v === null || v === undefined) return 'null';
  if (typeof v === 'number') return String(v);
  if (typeof v === 'boolean') return v ? 'true' : 'false';
  if (Array.isArray(v)) return `array[${v.map(q).join(', ')}]::text[]`;
  return `'${String(v).replace(/'/g, "''")}'`;
};
const row = (vals: unknown[]) => `(${vals.map(q).join(', ')})`;

function buildSeed(categories: Category[], products: ProductWithRelations[], collections: Collection[]): { sql: string; pages: number } {
  const out: string[] = [];
  out.push('-- Généré par scripts/generate-seed.ts — ne pas modifier à la main.');
  out.push('-- Contenu de DÉMONSTRATION (is_demo = true) : supprimable depuis l’administration.');
  out.push('begin;');

  out.push(`insert into public.store_settings (id, data) values (1, ${q(JSON.stringify(defaultSettings))}::jsonb)
    on conflict (id) do update set data = excluded.data;`);

  out.push('insert into public.delivery_zones (id, name, description, fee, free_from, estimate, is_pickup, is_active, sort_order) values');
  out.push(defaultZones.map((z) => row([z.id, z.name, z.description, z.fee, z.free_from, z.estimate, z.is_pickup, z.is_active, z.sort_order])).join(',\n') + '\non conflict (id) do nothing;');

  out.push('insert into public.categories (id, slug, name, description, image_url, sort_order, is_published) values');
  out.push(categories.map((c) => row([c.id, c.slug, c.name, c.description, c.image_url, c.sort_order, c.is_published])).join(',\n') + '\non conflict (id) do nothing;');

  out.push(`insert into public.products (id, slug, name, category_id, short_description, description, details, price, compare_at_price,
    status, is_featured, is_new, condition_note, tags, option1_name, option2_name, sort_order, is_demo, published_at, created_at) values`);
  out.push(products.map((p) => row([p.id, p.slug, p.name, p.category_id, p.short_description, p.description, p.details, p.price,
    p.compare_at_price, p.status, p.is_featured, p.is_new, p.condition_note, p.tags, p.option1_name, p.option2_name, p.sort_order,
    p.is_demo, p.published_at, p.created_at])).join(',\n') + '\non conflict (id) do nothing;');

  out.push('insert into public.product_variants (id, product_id, sku, option1, option2, color_hex, price_override, stock, is_active, position) values');
  out.push(products.flatMap((p) => p.variants.map((v) => row([v.id, v.product_id, v.sku, v.option1, v.option2, v.color_hex, v.price_override, v.stock, v.is_active, v.position]))).join(',\n') + '\non conflict (id) do nothing;');

  out.push('insert into public.product_images (id, product_id, url, thumb_url, alt, width, height, position) values');
  out.push(products.flatMap((p) => p.images.map((i) => row([i.id, i.product_id, i.url, i.thumb_url, i.alt, i.width, i.height, i.position]))).join(',\n') + '\non conflict (id) do nothing;');

  out.push('insert into public.collections (id, slug, name, description, image_url, is_featured, is_published, sort_order, is_demo) values');
  out.push(collections.map((c) => row([c.id, c.slug, c.name, c.description, c.image_url, c.is_featured, c.is_published, c.sort_order, c.is_demo])).join(',\n') + '\non conflict (id) do nothing;');
  out.push('insert into public.collection_products (collection_id, product_id, position) values');
  out.push(collections.flatMap((c) => c.product_ids.map((pid, i) => row([c.id, pid, i]))).join(',\n') + '\non conflict do nothing;');

  const legalDir = join(import.meta.dirname, '..', 'content', 'legal');
  const pages = readdirSync(legalDir).filter((f) => f.endsWith('.md')).sort();
  out.push('insert into public.pages (slug, title, body, is_published) values');
  out.push(pages.map((f) => {
    const body = readFileSync(join(legalDir, f), 'utf8');
    const title = /^# (.+)$/m.exec(body)?.[1] ?? f;
    return row([f.replace(/\.md$/, ''), title, body, true]);
  }).join(',\n') + '\non conflict (slug) do nothing;');

  out.push('commit;');
  return { sql: out.join('\n\n') + '\n', pages: pages.length };
}

const target = join(import.meta.dirname, '..', 'supabase', 'seed.sql');
const shop = buildSeed(shopCategories, shopProducts, shopCollections);
writeFileSync(target, shop.sql);
console.log(`seed.sql généré : ${shopProducts.length} produits, ${shopCategories.length} catégories, ${shop.pages} pages.`);
const fixture = buildSeed(demoCategories, demoProducts, demoCollections);
writeFileSync(join(import.meta.dirname, '..', 'tests', 'db', 'fixture-seed.sql'), fixture.sql);
console.log(`tests/db/fixture-seed.sql généré : ${demoProducts.length} produits illustrés.`);

// Fichier unique « tout-en-un » pour l'éditeur SQL de Supabase (installation sans ligne de commande)
import { readdirSync as rd } from 'node:fs';
const migDir = join(import.meta.dirname, '..', 'supabase', 'migrations');
const all = [
  '-- Byamashop — installation complète (migrations + contenu de démonstration).',
  '-- À coller UNE SEULE FOIS dans Supabase › SQL Editor sur un projet neuf.',
  ...rd(migDir).filter((f) => f.endsWith('.sql')).sort().map((f) => `\n-- ===== ${f} =====\n` + readFileSync(join(migDir, f), 'utf8')),
  '\n-- ===== seed.sql =====\n' + readFileSync(target, 'utf8'),
].join('\n');
writeFileSync(join(import.meta.dirname, '..', 'supabase', 'installation-complete.sql'), all);
console.log('installation-complete.sql généré.');
