/**
 * CATALOGUE DE LA BOUTIQUE (vrais produits, photos de la boutique)
 * --------------------------------------------------------------------------
 * Produits et photos fournis par la boutique (novembre 2026). Les noms et descriptions
 * ne reprennent que ce qui figure sur les étiquettes et les photos ; tout le reste
 * (poids, contenance, composition) est marqué « à préciser ».
 *
 * PRIX : communiqués par la boutique le 27 novembre 2026 (unité, douzaine, lots, sacs).
 *   « 5 kg 6000f / 20 kg 20.000f » = savon hammam (confirmé par la boutique).
 *   Thon : vendu uniquement par lots de 3, 6 ou 12 ; on peut commander plusieurs lots.
 * STOCKS : 10 par format (choix de la boutique, à ajuster plus tard).
 */
import type { Category, Collection, Product, ProductImage, ProductVariant, ProductWithRelations } from '../../lib/types.ts';
import { demoId } from '../demo/ids.ts';

const TIMESTAMP = '2026-11-25T09:00:00.000Z';

const CATEGORY_DEFS: { slug: string; name: string; description: string; image: string }[] = [
  { slug: 'parfums', name: 'Parfums', description: 'Huiles de parfum en flacon roll-on, plusieurs senteurs selon arrivage.', image: 'huile-de-parfum' },
  { slug: 'produits-du-maroc', name: 'Produits du Maroc', description: 'Savon noir beldi, savon Nila et graisse de chameau du Sahara marocain.', image: 'savon-hammam-beldi' },
  { slug: 'epicerie', name: 'Épicerie', description: 'Thon, fromage et produits du quotidien.', image: 'thon-aguilla' },
];

export const shopCategories: Category[] = CATEGORY_DEFS.map((c, i) => ({
  id: demoId('category:' + c.slug),
  slug: c.slug,
  name: c.name,
  description: c.description,
  image_url: `/products/${c.image}-thumb.webp`,
  sort_order: i,
  is_published: true,
}));

interface Spec {
  slug: string;
  name: string;
  cat: string;
  /** Formats de vente et prix (FCFA), tels que communiqués par la boutique */
  formats: { label: string; price: number }[];
  /** Nom du choix affiché sur la fiche (« Format », « Quantité »…) */
  formatName?: string;
  /** Second choix sans couleur (ex. senteurs) : une variante par format × valeur */
  choice?: { name: string; values: string[] };
  photo: string;
  imageAlt: string;
  short: string;
  description: string;
  details: string;
  tags: string[];
}

const SPECS: Spec[] = [
  {
    slug: 'huile-de-parfum-roll-on', name: 'Huile de parfum en roll-on', cat: 'parfums',
    formats: [{ label: 'À l’unité', price: 1500 }, { label: 'Douzaine (12 flacons)', price: 13500 }],
    // liste communiquée par la boutique le 5 décembre 2026 (affiche « Les senteurs disponibles »)
    choice: { name: 'Senteur (inspirée de)', values: ['Le Male Elixir', '1 Million', 'Escada', 'Allure Femme', 'Miss Dior', 'Kayali Vanille', 'Kayali Wedding', 'Chanel N°5', 'Evidence', 'Mon Guerlain', 'Kayali Pistachio'] },
    photo: 'huile-de-parfum', imageAlt: 'Flacons roll-on d’huile de parfum à bouchon noir, étiquetés par senteur',
    short: 'Huile parfumée en roll-on, à l’unité ou à la douzaine.',
    description: 'Des huiles de parfum en flacon roll-on en verre, faciles à glisser dans un sac. Quelques touches suffisent sur les poignets ou dans le cou.\n\nChoisissez votre senteur parmi onze inspirations, à l’unité ou à la douzaine.\n\nNos huiles sont inspirées des parfums cités : elles ne sont ni fabriquées ni distribuées par les marques correspondantes, dont les noms servent uniquement à décrire la senteur.',
    details: 'Contenance : à préciser par la boutique\nSenteurs : 11 inspirations, au choix',
    tags: ['parfum', 'huile', 'roll-on', 'senteur'],
  },
  {
    slug: 'graisse-de-chameau', name: 'Graisse de chameau du Sahara marocain', cat: 'produits-du-maroc',
    formats: [{ label: 'À l’unité', price: 2000 }, { label: 'Douzaine (12 pots)', price: 20000 }],
    photo: 'graisse-de-chameau', imageAlt: 'Pots en verre de graisse de chameau du Sahara marocain, marque Afrique Soap',
    short: 'En pot de verre, marque Afrique Soap.',
    description: 'Graisse de chameau en pot de verre à couvercle doré, présentée sur son étiquette comme « Graisse de chameau du Sahara marocain » (marque Afrique Soap). Un produit traditionnel de soin.',
    details: 'Marque : Afrique Soap\nContenance : à préciser par la boutique\nConseils d’utilisation : à préciser par la boutique',
    tags: ['soin', 'maroc', 'graisse de chameau'],
  },
  {
    slug: 'savon-hammam-beldi', name: 'Savon hammam (savon noir beldi)', cat: 'produits-du-maroc',
    formats: [{ label: 'Sac de 5 kg', price: 6000 }, { label: 'Sac de 20 kg', price: 20000 }], formatName: 'Poids',
    photo: 'savon-hammam-beldi', imageAlt: 'Savon noir beldi à l’huile d’olive dans son sachet',
    short: 'Savon noir beldi à l’huile d’olive, en sac de 5 ou 20 kg.',
    description: 'Le savon noir du hammam, à la texture pâteuse traditionnelle, présenté en sachet. L’emballage indique « Savon Beldi » et un extrait d’huile d’olive.',
    details: 'Vendu en sac de 5 kg ou de 20 kg',
    tags: ['savon', 'hammam', 'beldi', 'maroc'],
  },
  {
    slug: 'savon-nila-fleur', name: 'Savon Nila fleur', cat: 'produits-du-maroc',
    formats: [{ label: 'À l’unité', price: 1500 }, { label: 'Douzaine (12 savons)', price: 11000 }],
    photo: 'savon-nila-fleur', imageAlt: 'Deux savons bleus en forme de rose dans un sachet transparent noué de raphia',
    short: 'Savon bleu en forme de rose, noué de raphia.',
    description: 'Un savon bleu moulé en forme de fleur, présenté dans un sachet transparent noué de raphia. Joli à offrir comme à utiliser au quotidien.',
    details: 'Composition et poids : à préciser par la boutique',
    tags: ['savon', 'nila', 'cadeau'],
  },
  {
    slug: 'thon-aguilla-huile-vegetale', name: 'Thon à l’huile végétale Aguilla', cat: 'epicerie',
    formats: [{ label: 'Lot de 3 boîtes', price: 1500 }, { label: 'Lot de 6 boîtes', price: 2500 }, { label: 'Douzaine (12 boîtes)', price: 4800 }], formatName: 'Quantité',
    photo: 'thon-aguilla', imageAlt: 'Boîte de thon Aguilla à l’huile végétale',
    short: 'Thon à l’huile végétale, par lot de 3, 6 ou 12 boîtes.',
    description: 'Thon à l’huile végétale de la marque Aguilla, en boîte.\n\nVendu uniquement par lots de 3, 6 ou 12 boîtes. Pour plus de boîtes, choisissez la douzaine et augmentez la quantité : 2 douzaines, 3 douzaines…',
    details: 'Marque : Aguilla\nVente par lots : 3, 6 ou 12 boîtes (pas à l’unité)\nPoids net : à préciser par la boutique',
    tags: ['thon', 'épicerie', 'conserve'],
  },
  {
    slug: 'fromage-les-enfants-96-portions', name: 'Fromage Les Enfants, 96 portions', cat: 'epicerie',
    formats: [{ label: 'Boîte de 96 portions', price: 8500 }],
    photo: 'fromage-les-enfants', imageAlt: 'Boîte de fromage Les Enfants Original, 96 portions',
    short: 'Boîte de 96 portions, recette Original.',
    description: 'Fromage en portions de la marque Les Enfants, recette Original, en boîte de 96 portions.',
    details: 'Marque : Les Enfants\nContenu : 96 portions\nPoids net : à préciser par la boutique',
    tags: ['fromage', 'épicerie'],
  },
];

const catId = (slug: string) => demoId('category:' + slug);
const pid = (slug: string) => demoId('product:' + slug);

export const shopProducts: ProductWithRelations[] = SPECS.map((s, i) => {
  const id = pid(s.slug);
  const product: Product = {
    id,
    slug: s.slug,
    name: s.name,
    category_id: catId(s.cat),
    short_description: s.short,
    description: s.description,
    details: s.details,
    price: Math.min(...s.formats.map((f) => f.price)),
    compare_at_price: null,
    status: 'published',
    is_featured: true,
    is_new: false,
    condition_note: null,
    tags: s.tags,
    option1_name: s.formatName ?? 'Format',
    option2_name: s.choice?.name ?? 'Couleur',
    seo_title: null,
    seo_description: null,
    sort_order: i,
    is_demo: false, // vrais produits de la boutique (non supprimés avec le contenu de démonstration)
    published_at: TIMESTAMP,
    created_at: new Date(Date.parse(TIMESTAMP) + i * 60_000).toISOString(),
    updated_at: TIMESTAMP,
  };
  // un seul format : pas de choix affiché ; sinon, une variante par format (× valeur du second choix) avec son prix
  const single = s.formats.length === 1;
  const values: (string | null)[] = s.choice?.values ?? [null];
  const variants: ProductVariant[] = s.formats.flatMap((f) => values.map((v) => ({ f, v }))).map(({ f, v }, position) => ({
    id: demoId(`variant:${s.slug}:${single ? '-' : f.label}:${v ?? '-'}`),
    product_id: id,
    sku: null,
    option1: single ? null : f.label,
    option2: v,
    color_hex: null,
    price_override: f.price === product.price ? null : f.price,
    stock: 10, // stock provisoire
    is_active: true,
    position,
  }));
  const images: ProductImage[] = [{
    id: demoId(`image:${s.slug}:1`),
    product_id: id,
    url: `/products/${s.photo}.webp`,
    thumb_url: `/products/${s.photo}-thumb.webp`,
    alt: s.imageAlt,
    width: 800,
    height: 1000,
    position: 0,
  }];
  return { ...product, variants, images };
});

export const shopCollections: Collection[] = [
  {
    slug: 'rituel-hammam', name: 'Rituel hammam',
    description: 'Savon noir beldi, savon Nila et graisse de chameau pour un moment de soin à la maison.',
    image_url: '/products/graisse-de-chameau-collection.webp',
    product_ids: ['savon-hammam-beldi', 'savon-nila-fleur', 'graisse-de-chameau'],
  },
  {
    slug: 'idees-cadeaux', name: 'Idées cadeaux',
    description: 'Huiles de parfum et savons fleurs, faciles à offrir.',
    image_url: '/products/huile-de-parfum-collection.webp',
    product_ids: ['huile-de-parfum-roll-on', 'savon-nila-fleur'],
  },
  {
    slug: 'epicerie-du-quotidien', name: 'L’épicerie du quotidien',
    description: 'Thon et fromage en portions pour la maison.',
    image_url: '/products/thon-aguilla-collection.webp',
    product_ids: ['thon-aguilla-huile-vegetale', 'fromage-les-enfants-96-portions'],
  },
].map((c, i) => ({
  ...c,
  id: demoId('collection:' + c.slug),
  is_featured: true,
  is_published: true,
  sort_order: i,
  is_demo: false,
  product_ids: c.product_ids.map(pid),
}));
