/**
 * Catalogue utilisé par le site en mode démonstration (et pour le fichier seed.sql) :
 *  - par défaut, les vrais produits de la boutique (src/data/shop) ;
 *  - VITE_DEMO_CATALOG=illustrated : le catalogue illustré de 34 produits fictifs
 *    (src/data/demo), qui sert de jeu d'essai aux tests de bout en bout.
 */
import { demoCategories, demoCollections, demoProducts } from './demo/catalog';
import { shopCategories, shopCollections, shopProducts } from './shop/catalog';

const illustrated = import.meta.env?.VITE_DEMO_CATALOG === 'illustrated';

export const catalogCategories = illustrated ? demoCategories : shopCategories;
export const catalogProducts = illustrated ? demoProducts : shopProducts;
export const catalogCollections = illustrated ? demoCollections : shopCollections;
/** Identifiant du jeu de données : change la clé de stockage du mode démo quand on change de catalogue. */
export const catalogId = illustrated ? 'illustrated' : 'shop-2026-11-25';
