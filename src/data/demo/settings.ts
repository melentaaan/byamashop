import type { DeliveryZone, StoreSettings } from '../../lib/types.ts';
import { demoId } from './ids.ts';

/**
 * Réglages initiaux. WhatsApp, adresse et frais de livraison proviennent du site d'origine
 * (products.js) ; Instagram et TikTok proviennent de l'affiche promotionnelle de la boutique
 * (novembre 2026). Téléphone : numéro d'origine conservé (choix de la boutique, 5 déc. 2026).
 * Paiement à la livraison : désactivé (choix de la boutique, 5 déc. 2026).
 */
export const defaultSettings: StoreSettings = {
  business_name: 'Byamashop',
  tagline: 'Parfums, soins & belles trouvailles',
  announcement: 'Livraison à Dakar et partout au Sénégal · Paiement par Wave ou Orange Money',
  whatsapp: '221764091727',
  phone: '+221 76 409 17 27',
  email: '',
  address: 'Dakar, Sénégal',
  opening_hours: '',
  socials: { instagram: 'https://www.instagram.com/maman_kaloga/', tiktok: 'https://www.tiktok.com/@farashop825', facebook: '', snapchat: '' },
  payments: {
    wave: {
      enabled: true,
      account_number: '',
      account_name: '',
      payment_link: '',
      instructions:
        "Envoyez le montant total par Wave en indiquant votre référence de commande. Votre paiement est validé dès que nous l'avons vérifié — vous recevez alors une confirmation.",
    },
    orange_money: {
      enabled: true,
      account_number: '',
      account_name: '',
      payment_link: '',
      instructions:
        "Envoyez le montant total par Orange Money en indiquant votre référence de commande. Votre paiement est validé dès que nous l'avons vérifié — vous recevez alors une confirmation.",
    },
    cash_on_delivery: {
      enabled: false, // pas de paiement à la livraison (choix de la boutique)
      account_number: '',
      account_name: '',
      payment_link: '',
      instructions: 'Vous réglez en espèces au moment de la livraison. Merci de préparer le montant exact si possible.',
    },
  },
  hero: {
    eyebrow: 'Boutique en ligne · Dakar',
    title: 'Parfums, soins & *belles trouvailles*',
    subtitle:
      'Huiles de parfum, savon noir beldi, savon Nila, graisse de chameau et épicerie du quotidien : une sélection soignée, livrée chez vous partout au Sénégal.',
    cta_label: 'Découvrir la boutique',
    cta_href: '/boutique',
    image_url: '/products/huile-de-parfum-hero.webp',
  },
  banners: [
    {
      id: 'banner-parfums',
      enabled: true,
      eyebrow: 'L’univers parfum',
      title: 'Huiles de parfum en roll-on',
      text: 'Des senteurs en flacon de poche, à porter au quotidien ou à offrir. Demandez-nous les senteurs du moment.',
      cta_label: 'Découvrir les parfums',
      cta_href: '/categorie/parfums',
      image_url: '/products/huile-de-parfum-banner.webp',
    },
  ],
  about:
    "Byamashop est une boutique sénégalaise en ligne : des huiles de parfum, des soins traditionnels du Maroc comme le savon noir beldi, le savon Nila et la graisse de chameau, et des produits d'épicerie du quotidien.\n\nNotre ambition : de beaux produits, des prix justes et un service humain, du premier message jusqu'à la livraison.",
  wholesale: {
    enabled: true,
    title: 'Revendeurs & commandes en gros',
    text: 'Vous êtes revendeuse, association ou organisez un événement ? Demandez-nous un devis pour des quantités : huiles de parfum, savons, graisse de chameau et épicerie.',
  },
  returns_summary: 'Conditions de retour et d’échange détaillées sur notre page dédiée.',
  shipping_summary: 'Dakar et banlieue, régions du Sénégal, ou retrait sur place.',
  newsletter_enabled: true,
  low_stock_threshold: 3,
  legal: { raison_sociale: '', forme_juridique: '', ninea: '', rccm: '', responsable_publication: '' },
  site_url: 'https://byamashop.netlify.app',
};

export const defaultZones: DeliveryZone[] = [
  { name: 'Dakar (centre & banlieue)', description: '', fee: 1500, estimate: '24 h', is_pickup: false },
  { name: 'Pikine / Guédiawaye / Rufisque', description: '', fee: 2000, estimate: '24 à 48 h', is_pickup: false },
  { name: 'Thiès / Mbour', description: '', fee: 3000, estimate: '48 à 72 h', is_pickup: false },
  { name: 'Autres régions', description: 'Expédition par transporteur', fee: 4000, estimate: '48 à 72 h', is_pickup: false },
  { name: 'Retrait sur place', description: 'Nous vous indiquons le lieu de retrait à la confirmation', fee: 0, estimate: 'Sur rendez-vous', is_pickup: true },
].map((z, i) => ({ ...z, id: demoId('zone:' + z.name), free_from: null, is_active: true, sort_order: i }));
