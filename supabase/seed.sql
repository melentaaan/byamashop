-- Généré par scripts/generate-seed.ts — ne pas modifier à la main.

-- Contenu de DÉMONSTRATION (is_demo = true) : supprimable depuis l’administration.

begin;

insert into public.store_settings (id, data) values (1, '{"business_name":"Byamashop","tagline":"Parfums, soins & belles trouvailles","announcement":"Livraison à Dakar et partout au Sénégal · Paiement par Wave ou Orange Money","whatsapp":"221764091727","phone":"+221 76 409 17 27","email":"","address":"Dakar, Sénégal","opening_hours":"","socials":{"instagram":"https://www.instagram.com/maman_kaloga/","tiktok":"https://www.tiktok.com/@farashop825","facebook":"","snapchat":""},"payments":{"wave":{"enabled":true,"account_number":"","account_name":"","payment_link":"","instructions":"Envoyez le montant total par Wave en indiquant votre référence de commande. Votre paiement est validé dès que nous l''avons vérifié — vous recevez alors une confirmation."},"orange_money":{"enabled":true,"account_number":"","account_name":"","payment_link":"","instructions":"Envoyez le montant total par Orange Money en indiquant votre référence de commande. Votre paiement est validé dès que nous l''avons vérifié — vous recevez alors une confirmation."},"cash_on_delivery":{"enabled":false,"account_number":"","account_name":"","payment_link":"","instructions":"Vous réglez en espèces au moment de la livraison. Merci de préparer le montant exact si possible."}},"hero":{"eyebrow":"Boutique en ligne · Dakar","title":"Parfums, soins & *belles trouvailles*","subtitle":"Huiles de parfum, savon noir beldi, savon Nila, graisse de chameau et épicerie du quotidien : une sélection soignée, livrée chez vous partout au Sénégal.","cta_label":"Découvrir la boutique","cta_href":"/boutique","image_url":"/products/huile-de-parfum-hero.webp"},"banners":[{"id":"banner-parfums","enabled":true,"eyebrow":"L’univers parfum","title":"Huiles de parfum en roll-on","text":"Des senteurs en flacon de poche, à porter au quotidien ou à offrir. Demandez-nous les senteurs du moment.","cta_label":"Découvrir les parfums","cta_href":"/categorie/parfums","image_url":"/products/huile-de-parfum-banner.webp"}],"about":"Byamashop est une boutique sénégalaise en ligne : des huiles de parfum, des soins traditionnels du Maroc comme le savon noir beldi, le savon Nila et la graisse de chameau, et des produits d''épicerie du quotidien.\n\nNotre ambition : de beaux produits, des prix justes et un service humain, du premier message jusqu''à la livraison.","wholesale":{"enabled":true,"title":"Revendeurs & commandes en gros","text":"Vous êtes revendeuse, association ou organisez un événement ? Demandez-nous un devis pour des quantités : huiles de parfum, savons, graisse de chameau et épicerie."},"returns_summary":"Conditions de retour et d’échange détaillées sur notre page dédiée.","shipping_summary":"Dakar et banlieue, régions du Sénégal, ou retrait sur place.","newsletter_enabled":true,"low_stock_threshold":3,"legal":{"raison_sociale":"","forme_juridique":"","ninea":"","rccm":"","responsable_publication":""},"site_url":"https://byamashop.netlify.app"}'::jsonb)
    on conflict (id) do update set data = excluded.data;

insert into public.delivery_zones (id, name, description, fee, free_from, estimate, is_pickup, is_active, sort_order) values

('4b74ecd9-166c-4130-bd30-add31cff0ce2', 'Dakar (centre & banlieue)', '', 1500, null, '24 h', false, true, 0),
('ec5f5c6a-fbef-45e1-993d-2774a317b74b', 'Pikine / Guédiawaye / Rufisque', '', 2000, null, '24 à 48 h', false, true, 1),
('cfd717e5-1af7-4844-ab6c-a343c56e362a', 'Thiès / Mbour', '', 3000, null, '48 à 72 h', false, true, 2),
('778fab32-3913-4fad-bc41-40acbe9c286f', 'Autres régions', 'Expédition par transporteur', 4000, null, '48 à 72 h', false, true, 3),
('9cd2fbd7-6b79-44a6-a320-e96d8e71b6d4', 'Retrait sur place', 'Nous vous indiquons le lieu de retrait à la confirmation', 0, null, 'Sur rendez-vous', true, true, 4)
on conflict (id) do nothing;

insert into public.categories (id, slug, name, description, image_url, sort_order, is_published) values

('82fa91c5-8e37-4be8-a486-67c7f90a1daa', 'parfums', 'Parfums', 'Huiles de parfum en flacon roll-on, plusieurs senteurs selon arrivage.', '/products/huile-de-parfum-thumb.webp', 0, true),
('3f60feaa-a957-4603-b8ac-e30814709cb1', 'produits-du-maroc', 'Produits du Maroc', 'Savon noir beldi, savon Nila et graisse de chameau du Sahara marocain.', '/products/savon-hammam-beldi-thumb.webp', 1, true),
('319841b9-03f1-4e6a-a842-9f9befce7974', 'epicerie', 'Épicerie', 'Thon, fromage et produits du quotidien.', '/products/thon-aguilla-thumb.webp', 2, true)
on conflict (id) do nothing;

insert into public.products (id, slug, name, category_id, short_description, description, details, price, compare_at_price,
    status, is_featured, is_new, condition_note, tags, option1_name, option2_name, sort_order, is_demo, published_at, created_at) values

('594c9757-295e-4c6c-a4a1-cc258aca876a', 'huile-de-parfum-roll-on', 'Huile de parfum en roll-on', '82fa91c5-8e37-4be8-a486-67c7f90a1daa', 'Huile parfumée en roll-on, à l’unité ou à la douzaine.', 'Des huiles de parfum en flacon roll-on en verre, faciles à glisser dans un sac. Quelques touches suffisent sur les poignets ou dans le cou.

Choisissez votre senteur parmi onze inspirations, à l’unité ou à la douzaine.

Nos huiles sont inspirées des parfums cités : elles ne sont ni fabriquées ni distribuées par les marques correspondantes, dont les noms servent uniquement à décrire la senteur.', 'Contenance : à préciser par la boutique
Senteurs : 11 inspirations, au choix', 1500, null, 'published', true, false, null, array['parfum', 'huile', 'roll-on', 'senteur']::text[], 'Format', 'Senteur (inspirée de)', 0, false, '2026-11-25T09:00:00.000Z', '2026-11-25T09:00:00.000Z'),
('e2fc4249-861e-4d8c-8b57-d10f7ca3621a', 'graisse-de-chameau', 'Graisse de chameau du Sahara marocain', '3f60feaa-a957-4603-b8ac-e30814709cb1', 'En pot de verre, marque Afrique Soap.', 'Graisse de chameau en pot de verre à couvercle doré, présentée sur son étiquette comme « Graisse de chameau du Sahara marocain » (marque Afrique Soap). Un produit traditionnel de soin.', 'Marque : Afrique Soap
Contenance : à préciser par la boutique
Conseils d’utilisation : à préciser par la boutique', 2000, null, 'published', true, false, null, array['soin', 'maroc', 'graisse de chameau']::text[], 'Format', 'Couleur', 1, false, '2026-11-25T09:00:00.000Z', '2026-11-25T09:01:00.000Z'),
('a7ca6e8e-50a8-496b-8d45-a78cac8d7cd1', 'savon-hammam-beldi', 'Savon hammam (savon noir beldi)', '3f60feaa-a957-4603-b8ac-e30814709cb1', 'Savon noir beldi à l’huile d’olive, en sac de 5 ou 20 kg.', 'Le savon noir du hammam, à la texture pâteuse traditionnelle, présenté en sachet. L’emballage indique « Savon Beldi » et un extrait d’huile d’olive.', 'Vendu en sac de 5 kg ou de 20 kg', 6000, null, 'published', true, false, null, array['savon', 'hammam', 'beldi', 'maroc']::text[], 'Poids', 'Couleur', 2, false, '2026-11-25T09:00:00.000Z', '2026-11-25T09:02:00.000Z'),
('ae13f24d-0333-4a28-9629-b2f397c98ec6', 'savon-nila-fleur', 'Savon Nila fleur', '3f60feaa-a957-4603-b8ac-e30814709cb1', 'Savon bleu en forme de rose, noué de raphia.', 'Un savon bleu moulé en forme de fleur, présenté dans un sachet transparent noué de raphia. Joli à offrir comme à utiliser au quotidien.', 'Composition et poids : à préciser par la boutique', 1500, null, 'published', true, false, null, array['savon', 'nila', 'cadeau']::text[], 'Format', 'Couleur', 3, false, '2026-11-25T09:00:00.000Z', '2026-11-25T09:03:00.000Z'),
('0c1f2357-7051-4ce8-b4f7-42f1c853bcca', 'thon-aguilla-huile-vegetale', 'Thon à l’huile végétale Aguilla', '319841b9-03f1-4e6a-a842-9f9befce7974', 'Thon à l’huile végétale, par lot de 3, 6 ou 12 boîtes.', 'Thon à l’huile végétale de la marque Aguilla, en boîte.

Vendu uniquement par lots de 3, 6 ou 12 boîtes. Pour plus de boîtes, choisissez la douzaine et augmentez la quantité : 2 douzaines, 3 douzaines…', 'Marque : Aguilla
Vente par lots : 3, 6 ou 12 boîtes (pas à l’unité)
Poids net : à préciser par la boutique', 1500, null, 'published', true, false, null, array['thon', 'épicerie', 'conserve']::text[], 'Quantité', 'Couleur', 4, false, '2026-11-25T09:00:00.000Z', '2026-11-25T09:04:00.000Z'),
('ee719d27-6c21-4614-8279-aa197f0e28b6', 'fromage-les-enfants-96-portions', 'Fromage Les Enfants, 96 portions', '319841b9-03f1-4e6a-a842-9f9befce7974', 'Boîte de 96 portions, recette Original.', 'Fromage en portions de la marque Les Enfants, recette Original, en boîte de 96 portions.', 'Marque : Les Enfants
Contenu : 96 portions
Poids net : à préciser par la boutique', 8500, null, 'published', true, false, null, array['fromage', 'épicerie']::text[], 'Format', 'Couleur', 5, false, '2026-11-25T09:00:00.000Z', '2026-11-25T09:05:00.000Z')
on conflict (id) do nothing;

insert into public.product_variants (id, product_id, sku, option1, option2, color_hex, price_override, stock, is_active, position) values

('0c5a67e0-2b42-4fc5-9232-5c22454f102f', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Le Male Elixir', null, null, 10, true, 0),
('c69e7722-092a-4381-9f6f-d0ac4d845a43', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', '1 Million', null, null, 10, true, 1),
('6c108dec-0f87-4295-b3be-5dc2edbccaf3', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Escada', null, null, 10, true, 2),
('47069dc2-9dbb-46d7-a8a0-7ac8d3b9e635', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Allure Femme', null, null, 10, true, 3),
('14a08bc3-a97f-4924-a2f2-49852a2bac26', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Miss Dior', null, null, 10, true, 4),
('c7f6b399-7262-4ae8-90e3-69cbcfe2785a', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Kayali Vanille', null, null, 10, true, 5),
('05eeb4c2-6613-451b-9615-c540e5f0b311', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Kayali Wedding', null, null, 10, true, 6),
('d1471ceb-4280-4b9e-ad22-7955a2fe80a8', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Chanel N°5', null, null, 10, true, 7),
('355c520e-1bc6-41c3-953a-e2789c5e887d', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Evidence', null, null, 10, true, 8),
('38c5c01e-423c-4817-b1ea-4b30afe24549', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Mon Guerlain', null, null, 10, true, 9),
('9db856a2-8e1c-4c8b-94b3-553899f2cd69', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'À l’unité', 'Kayali Pistachio', null, null, 10, true, 10),
('28fbc957-6b2c-4ed2-bae5-1221654db05c', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Le Male Elixir', null, 13500, 10, true, 11),
('feb526bb-5d52-4b5c-be17-dbc593f063c6', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', '1 Million', null, 13500, 10, true, 12),
('971715ab-06a2-4592-8d45-617933f54320', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Escada', null, 13500, 10, true, 13),
('1da0690d-d0d2-46b8-b886-510367ccfaae', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Allure Femme', null, 13500, 10, true, 14),
('7f3e370e-1ae4-4375-aef9-b0e86a52e8c7', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Miss Dior', null, 13500, 10, true, 15),
('ec96b4d2-81b4-4abb-8b85-7fcc87d2df7d', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Kayali Vanille', null, 13500, 10, true, 16),
('cbe9b829-fc14-4470-9979-c0c7dbb88a6e', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Kayali Wedding', null, 13500, 10, true, 17),
('a3d648e0-2141-4d85-bdf5-98da8b21f337', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Chanel N°5', null, 13500, 10, true, 18),
('2fc370b5-e51a-4c88-ab36-79b7324523a2', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Evidence', null, 13500, 10, true, 19),
('34bad0e1-88d1-4aa0-98a1-ca2bb6659262', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Mon Guerlain', null, 13500, 10, true, 20),
('8a66bba1-0332-45e8-b4e6-bbd756e465ce', '594c9757-295e-4c6c-a4a1-cc258aca876a', null, 'Douzaine (12 flacons)', 'Kayali Pistachio', null, 13500, 10, true, 21),
('c85e6c08-b1cd-461d-8976-94bae5fefff7', 'e2fc4249-861e-4d8c-8b57-d10f7ca3621a', null, 'À l’unité', null, null, null, 10, true, 0),
('e7a0c6db-4969-40c0-bd0f-5f45ca4c994a', 'e2fc4249-861e-4d8c-8b57-d10f7ca3621a', null, 'Douzaine (12 pots)', null, null, 20000, 10, true, 1),
('9a7fdf78-aead-4679-8aaa-26e6836d2177', 'a7ca6e8e-50a8-496b-8d45-a78cac8d7cd1', null, 'Sac de 5 kg', null, null, null, 10, true, 0),
('7af466a3-f7e2-45d0-9f4c-0ca9dec03f7e', 'a7ca6e8e-50a8-496b-8d45-a78cac8d7cd1', null, 'Sac de 20 kg', null, null, 20000, 10, true, 1),
('a9d467f4-6591-4a01-9e1a-de76003215fb', 'ae13f24d-0333-4a28-9629-b2f397c98ec6', null, 'À l’unité', null, null, null, 10, true, 0),
('d770a777-d2ab-40a8-bce0-2bbdd4a7ff3e', 'ae13f24d-0333-4a28-9629-b2f397c98ec6', null, 'Douzaine (12 savons)', null, null, 11000, 10, true, 1),
('3a7fb052-1cb4-4e29-aba8-a8046c37a96b', '0c1f2357-7051-4ce8-b4f7-42f1c853bcca', null, 'Lot de 3 boîtes', null, null, null, 10, true, 0),
('e1d11633-cd2c-4578-88a1-4e7dcf26bcea', '0c1f2357-7051-4ce8-b4f7-42f1c853bcca', null, 'Lot de 6 boîtes', null, null, 2500, 10, true, 1),
('462ab39e-5a80-4f63-8968-15fc99783029', '0c1f2357-7051-4ce8-b4f7-42f1c853bcca', null, 'Douzaine (12 boîtes)', null, null, 4800, 10, true, 2),
('7db63ebd-245d-4e92-9de0-b8476ed38fc4', 'ee719d27-6c21-4614-8279-aa197f0e28b6', null, null, null, null, null, 10, true, 0)
on conflict (id) do nothing;

insert into public.product_images (id, product_id, url, thumb_url, alt, width, height, position) values

('6fb494f0-7cb7-41bf-8f31-0262bcfee2b9', '594c9757-295e-4c6c-a4a1-cc258aca876a', '/products/huile-de-parfum.webp', '/products/huile-de-parfum-thumb.webp', 'Flacons roll-on d’huile de parfum à bouchon noir, étiquetés par senteur', 800, 1000, 0),
('1864e7ee-a57f-4e97-96dd-89b8396fa399', 'e2fc4249-861e-4d8c-8b57-d10f7ca3621a', '/products/graisse-de-chameau.webp', '/products/graisse-de-chameau-thumb.webp', 'Pots en verre de graisse de chameau du Sahara marocain, marque Afrique Soap', 800, 1000, 0),
('a728f1fd-c76c-4bb4-a74d-6ea71d988286', 'a7ca6e8e-50a8-496b-8d45-a78cac8d7cd1', '/products/savon-hammam-beldi.webp', '/products/savon-hammam-beldi-thumb.webp', 'Savon noir beldi à l’huile d’olive dans son sachet', 800, 1000, 0),
('eeac7742-0174-4903-a71a-2dbccad039b5', 'ae13f24d-0333-4a28-9629-b2f397c98ec6', '/products/savon-nila-fleur.webp', '/products/savon-nila-fleur-thumb.webp', 'Deux savons bleus en forme de rose dans un sachet transparent noué de raphia', 800, 1000, 0),
('6425edf4-a525-4117-852e-5f62c4a336f5', '0c1f2357-7051-4ce8-b4f7-42f1c853bcca', '/products/thon-aguilla.webp', '/products/thon-aguilla-thumb.webp', 'Boîte de thon Aguilla à l’huile végétale', 800, 1000, 0),
('58746bc4-a6a0-472b-ac26-ded2575318f1', 'ee719d27-6c21-4614-8279-aa197f0e28b6', '/products/fromage-les-enfants.webp', '/products/fromage-les-enfants-thumb.webp', 'Boîte de fromage Les Enfants Original, 96 portions', 800, 1000, 0)
on conflict (id) do nothing;

insert into public.collections (id, slug, name, description, image_url, is_featured, is_published, sort_order, is_demo) values

('265405e2-a9d3-4343-b8d6-cbe865979e79', 'rituel-hammam', 'Rituel hammam', 'Savon noir beldi, savon Nila et graisse de chameau pour un moment de soin à la maison.', '/products/graisse-de-chameau-collection.webp', true, true, 0, false),
('acea98c5-afe1-4d98-b1ca-7de7e61a91fa', 'idees-cadeaux', 'Idées cadeaux', 'Huiles de parfum et savons fleurs, faciles à offrir.', '/products/huile-de-parfum-collection.webp', true, true, 1, false),
('ce7de3da-dcd1-41d3-a322-0c6c718da735', 'epicerie-du-quotidien', 'L’épicerie du quotidien', 'Thon et fromage en portions pour la maison.', '/products/thon-aguilla-collection.webp', true, true, 2, false)
on conflict (id) do nothing;

insert into public.collection_products (collection_id, product_id, position) values

('265405e2-a9d3-4343-b8d6-cbe865979e79', 'a7ca6e8e-50a8-496b-8d45-a78cac8d7cd1', 0),
('265405e2-a9d3-4343-b8d6-cbe865979e79', 'ae13f24d-0333-4a28-9629-b2f397c98ec6', 1),
('265405e2-a9d3-4343-b8d6-cbe865979e79', 'e2fc4249-861e-4d8c-8b57-d10f7ca3621a', 2),
('acea98c5-afe1-4d98-b1ca-7de7e61a91fa', '594c9757-295e-4c6c-a4a1-cc258aca876a', 0),
('acea98c5-afe1-4d98-b1ca-7de7e61a91fa', 'ae13f24d-0333-4a28-9629-b2f397c98ec6', 1),
('ce7de3da-dcd1-41d3-a322-0c6c718da735', '0c1f2357-7051-4ce8-b4f7-42f1c853bcca', 0),
('ce7de3da-dcd1-41d3-a322-0c6c718da735', 'ee719d27-6c21-4614-8279-aa197f0e28b6', 1)
on conflict do nothing;

insert into public.pages (slug, title, body, is_published) values

('conditions-generales-de-vente', 'Conditions générales de vente', '> **Modèle à faire vérifier par un professionnel du droit avant la mise en ligne.** Ce texte est un modèle de départ : complétez les passages marqués « À COMPLÉTER » et vérifiez sa conformité avec la réglementation sénégalaise en vigueur.

# Conditions générales de vente

*Dernière mise à jour : [À COMPLÉTER : date de la dernière mise à jour]*

## 1. Objet et champ d''application

Les présentes conditions générales de vente (les « CGV ») régissent les ventes de produits conclues sur le site {{site_url}} (le « Site ») entre {{raison_sociale}}, exploitant la boutique {{nom_boutique}} (le « Vendeur »), et toute personne qui passe commande (le « Client »).

Les informations d''identification du Vendeur figurent dans les [mentions légales](/mentions-legales).

Toute commande implique l''acceptation des CGV en vigueur au moment de la commande. Le Vendeur peut les modifier à tout moment ; la version applicable est celle affichée sur le Site au jour de la commande.

Les ventes réalisées à distance sont notamment encadrées par la loi n° 2008-08 du 25 janvier 2008 sur les transactions électroniques et par la réglementation sénégalaise relative à la protection du consommateur.

## 2. Produits

Le Vendeur propose notamment des parfums, des produits de soin et des produits d''épicerie. La liste à jour des produits est celle présentée sur le site.

Chaque produit est présenté avec une description, un prix et, si possible, des photos. Les photos sont aussi fidèles que possible mais de légères différences (couleur, rendu des matières) peuvent exister selon l''écran utilisé.

Les produits sont proposés dans la limite des stocks disponibles. Si un produit devient indisponible après la commande, le Vendeur en informe le Client et lui propose un autre produit, un report ou le remboursement des sommes déjà versées.

### Articles de friperie (seconde main)

Les articles de friperie sont des **articles d''occasion**. Leur état (traces d''usure, défauts éventuels, taille) est décrit sur chaque fiche produit. Le Client achète l''article dans l''état décrit. Les conditions particulières de retour de ces articles sont précisées dans la page [Retours et remboursements](/retours-et-remboursements).

## 3. Prix

Les prix sont indiqués en francs CFA (FCFA / XOF), [À COMPLÉTER : préciser « toutes taxes comprises » ou le régime de TVA applicable au Vendeur].

Les frais de livraison ne sont pas inclus dans le prix des produits. Ils dépendent de la zone de livraison choisie, sont indiqués sur la page [Livraison](/livraison) et affichés avant la validation de la commande.

Le prix applicable est celui affiché au moment de la validation de la commande. En cas d''erreur manifeste de prix (par exemple une erreur de saisie évidente), le Vendeur peut annuler la commande après en avoir informé le Client, qui sera remboursé des sommes éventuellement versées.

## 4. Commande

### 4.1 Passation de la commande

Le Client peut commander sans créer de compte. Il indique :

- son nom ;
- son numéro de téléphone ;
- son adresse e-mail (facultative) ;
- sa zone de livraison et son adresse ;
- son mode de paiement.

Avant de valider, le Client peut vérifier le récapitulatif de sa commande (produits, quantités, prix, frais de livraison, total) et corriger d''éventuelles erreurs.

### 4.2 Référence et confirmation

À la validation, une **référence de commande** est affichée au Client. Il est conseillé de la conserver : elle sera demandée pour tout échange concernant la commande.

La commande n''est définitivement acceptée qu''après confirmation par le Vendeur (par téléphone, WhatsApp, SMS ou e-mail). Le Vendeur peut refuser ou annuler une commande pour un motif légitime (produit indisponible, adresse non desservie, informations incomplètes, impossibilité de joindre le Client, litige antérieur, etc.).

### 4.3 Échanges par WhatsApp

Le Client peut contacter le Vendeur par WhatsApp au {{whatsapp}} pour poser des questions ou discuter de sa commande. **L''ouverture d''une conversation WhatsApp ou l''envoi d''un message ne vaut pas confirmation de commande** : seule la confirmation expresse du Vendeur engage celui-ci.

## 5. Paiement

Les moyens de paiement acceptés sont :

- **Wave** ;
- **Orange Money**.

Le paiement à la livraison n''est pas proposé : la commande est réglée par Wave ou Orange Money avant son expédition.

Les paiements par Wave et Orange Money sont **vérifiés et confirmés manuellement** par le Vendeur ; ils ne sont pas validés automatiquement par le Site. **Le paiement n''est considéré comme reçu qu''une fois confirmé par le Vendeur.** Le Client doit indiquer sa référence de commande lors du paiement, ou la communiquer au Vendeur, afin de faciliter le rapprochement.

[À COMPLÉTER : délai dans lequel le paiement doit être effectué avant annulation de la commande, ex. 24 heures]

[À COMPLÉTER : préciser si un acompte est exigé pour certaines commandes ou certaines zones]

Le Vendeur ne collecte ni ne conserve les codes ou identifiants de paiement du Client. Ne communiquez jamais votre code secret Wave ou Orange Money.

## 6. Livraison

Les modalités de livraison (zones, frais, délais indicatifs, remise du colis) sont décrites sur la page [Livraison](/livraison), qui fait partie intégrante des présentes CGV.

## 7. Retours, échanges et remboursements

Les conditions de retour, d''échange et de remboursement sont décrites sur la page [Retours et remboursements](/retours-et-remboursements), qui fait partie intégrante des présentes CGV.

## 8. Garanties

Le Vendeur s''engage à livrer des produits conformes à leur description. Le Client bénéficie des garanties prévues par la réglementation applicable, notamment en cas de défaut de conformité ou de vice caché.

[À COMPLÉTER : préciser toute garantie commerciale éventuelle offerte par la boutique, ou indiquer qu''aucune garantie commerciale n''est proposée en plus des garanties légales]

Pour les articles de friperie, les défauts décrits sur la fiche produit ne constituent pas un défaut de conformité.

## 9. Responsabilité

Le Vendeur n''est pas responsable de l''inexécution de ses obligations lorsqu''elle est due au fait du Client (adresse erronée, absence lors de la livraison, etc.), au fait d''un tiers ou à un cas de force majeure.

Les parfums, huiles et cosmétiques doivent être utilisés conformément à leur notice. Il est recommandé de faire un test sur une petite zone de peau avant la première utilisation.

## 10. Données personnelles

Les données collectées lors de la commande sont traitées conformément à notre [politique de confidentialité](/confidentialite).

## 11. Service client et réclamations

Pour toute question ou réclamation :

- téléphone : {{telephone}} ;
- WhatsApp : {{whatsapp}} ;
- e-mail : {{email}} ;
- formulaire : [page Contact](/contact).

Merci d''indiquer votre référence de commande. [À COMPLÉTER : délai de réponse indicatif aux réclamations, ex. 48 heures ouvrables]

## 12. Droit applicable et litiges

Les présentes CGV sont soumises au droit sénégalais.

En cas de litige, le Client est invité à contacter d''abord le service client afin de rechercher une solution amiable. À défaut d''accord, le litige sera porté devant les juridictions compétentes [À COMPLÉTER : préciser la juridiction compétente, ex. tribunaux de Dakar, sous réserve des règles protectrices du consommateur]. Le Client peut également s''adresser aux associations de consommateurs ou aux services administratifs compétents en matière de protection du consommateur.
', true),
('confidentialite', 'Politique de confidentialité', '> **Modèle à faire vérifier par un professionnel du droit avant la mise en ligne.** Ce texte est un modèle de départ : complétez les passages marqués « À COMPLÉTER » et vérifiez sa conformité avec la réglementation sénégalaise en vigueur.

# Politique de confidentialité

*Dernière mise à jour : [À COMPLÉTER : date de la dernière mise à jour]*

{{nom_boutique}} accorde une grande importance à la protection de vos données personnelles. Cette politique explique quelles données nous collectons, pourquoi, combien de temps nous les conservons et quels sont vos droits.

Elle s''applique au site {{site_url}} et s''inscrit dans le cadre de la loi n° 2008-12 du 25 janvier 2008 sur la protection des données à caractère personnel.

## 1. Responsable du traitement

Le responsable du traitement est {{raison_sociale}} ({{forme_juridique}}), {{adresse}}.

Contact pour toute question relative à vos données : {{email}} — téléphone {{telephone}}.

## 2. Données collectées

Nous collectons uniquement les données nécessaires :

- **Commande** : nom, numéro de téléphone, adresse e-mail (facultative), zone et adresse de livraison, produits commandés, montants, mode de paiement choisi, référence de commande, statut de la commande et du paiement.
- **Paiement** : les informations permettant de rapprocher un paiement Wave ou Orange Money de votre commande (ex. numéro ayant payé, montant, référence de transaction). Nous ne collectons jamais vos codes secrets.
- **Messages de contact** : nom, coordonnées et contenu du message envoyé via le formulaire de contact.
- **Newsletter** : adresse e-mail, uniquement si vous avez coché la case de consentement, ainsi que la date de ce consentement.
- **Échanges WhatsApp** : si vous choisissez de nous contacter par WhatsApp, les messages et informations que vous y partagez.
- **Données techniques** : données de connexion nécessaires au fonctionnement et à la sécurité du site, traitées par nos hébergeurs (ex. adresse IP dans les journaux techniques).

## 3. Finalités et bases légales

- **Traiter et livrer vos commandes**, vérifier les paiements, assurer le service après-vente : exécution du contrat conclu avec vous.
- **Répondre à vos messages** : votre demande et notre intérêt légitime à vous répondre.
- **Vous envoyer la newsletter** : votre consentement, que vous pouvez retirer à tout moment.
- **Respecter nos obligations légales**, notamment comptables et fiscales : obligation légale.
- **Assurer la sécurité du site** et prévenir la fraude : intérêt légitime.

Nous ne vendons pas vos données et ne les utilisons pas à des fins de publicité ciblée.

## 4. Durées de conservation

- Données de commande : [À COMPLÉTER : durée, ex. durée nécessaire à la gestion de la commande et du service après-vente, puis archivage pendant la durée légale de conservation des pièces comptables, à vérifier]
- Messages de contact : [À COMPLÉTER : durée, ex. 1 an après le dernier échange]
- Adresse e-mail newsletter : jusqu''à votre désinscription, puis [À COMPLÉTER : durée de conservation de la preuve du consentement, ex. 3 ans]
- Journaux techniques : selon la politique de nos hébergeurs [À COMPLÉTER : vérifier les durées appliquées]

## 5. Destinataires et sous-traitants

Vos données sont accessibles uniquement aux personnes de la boutique qui en ont besoin, et aux prestataires suivants, dans la limite de leur mission :

- **Netlify** (hébergement du site, États-Unis) [À COMPLÉTER : à vérifier — conditions contractuelles et localisation des données] ;
- **Supabase** (base de données, authentification de l''administration et stockage de fichiers) — région d''hébergement : [À COMPLÉTER : région choisie, à vérifier] ;
- **livreurs** ou sociétés de livraison : nom, téléphone et adresse, uniquement pour la livraison [À COMPLÉTER : nom du prestataire de livraison le cas échéant] ;
- **Wave** et **Orange Money** : lorsque vous payez par ces services, vos données sont traitées par ces opérateurs selon leurs propres politiques de confidentialité ;
- **WhatsApp (Meta)** : uniquement si vous choisissez de nous contacter par WhatsApp ; vos échanges sont alors soumis aux conditions et à la politique de confidentialité de WhatsApp ;
- [À COMPLÉTER : service d''envoi d''e-mails ou de newsletter utilisé, le cas échéant] ;
- les autorités, lorsque la loi l''exige.

## 6. Transferts hors du Sénégal

Certains prestataires (notamment Netlify, Supabase selon la région choisie, et Meta pour WhatsApp) peuvent traiter des données en dehors du Sénégal. La loi sénégalaise encadre ces transferts, qui peuvent nécessiter un niveau de protection suffisant ou une autorisation de la CDP. [À COMPLÉTER : à vérifier avec un professionnel — garanties mises en place et formalités éventuelles auprès de la CDP pour ces transferts]

## 7. Stockage dans votre navigateur (localStorage)

Le site enregistre votre **panier** et vos **favoris** dans le stockage local de votre navigateur (localStorage). Ces informations restent sur votre appareil, ne nous sont pas transmises tant que vous ne passez pas commande et servent uniquement au fonctionnement du site. Vous pouvez les supprimer en vidant les données de navigation de votre navigateur.

Par défaut, **le site n''utilise aucun cookie publicitaire ni outil de suivi publicitaire**. [À COMPLÉTER : si un outil de mesure d''audience ou autre service tiers est ajouté, le mentionner ici et recueillir le consentement si nécessaire]

## 8. Newsletter

L''inscription à la newsletter est facultative et nécessite votre consentement explicite. Vous pouvez vous désinscrire à tout moment [À COMPLÉTER : moyen de désinscription, ex. lien présent dans chaque e-mail] ou en nous écrivant à {{email}}.

## 9. Sécurité

Nous prenons des mesures raisonnables pour protéger vos données : connexion chiffrée (HTTPS), accès à l''administration réservé aux personnes autorisées et protégé par authentification, règles d''accès à la base de données, choix de prestataires reconnus. Aucun système n''étant infaillible, nous vous informerons, lorsque la loi l''exige, de toute violation de données susceptible de vous concerner.

## 10. Vos droits

Conformément à la loi n° 2008-12, vous disposez notamment des droits suivants :

- **droit d''accès** à vos données ;
- **droit de rectification** des données inexactes ou incomplètes ;
- **droit d''opposition**, pour des motifs légitimes, et à tout moment pour la prospection (newsletter) ;
- **droit de suppression** des données qui ne sont plus nécessaires ou dont le traitement n''est pas justifié.

Pour exercer vos droits, écrivez à {{email}} ou contactez-nous via la [page Contact](/contact), en précisant votre demande et, si possible, votre référence de commande. Nous pourrons vous demander de justifier votre identité. Nous répondons dans les meilleurs délais [À COMPLÉTER : délai de réponse, à vérifier au regard de la loi].

Certaines données doivent être conservées pour respecter une obligation légale (par exemple comptable) et ne peuvent pas être supprimées immédiatement.

## 11. Réclamation auprès de la CDP

Si vous estimez que vos droits ne sont pas respectés, vous pouvez introduire une réclamation auprès de la **Commission de Protection des Données Personnelles (CDP)** du Sénégal. [À COMPLÉTER : coordonnées à jour de la CDP, à vérifier sur son site officiel]

## 12. Formalités auprès de la CDP

Les traitements de données personnelles peuvent devoir faire l''objet d''une déclaration ou d''une demande d''autorisation préalable auprès de la CDP.

Statut : [À COMPLÉTER : déclaration effectuée (numéro et date) ou en cours, à vérifier avec la CDP]

## 13. Modifications

Nous pouvons modifier cette politique. La date de mise à jour figure en haut de la page. En cas de changement important, nous vous en informerons par un moyen approprié.

Voir aussi : [mentions légales](/mentions-legales) et [conditions générales de vente](/conditions-generales-de-vente).
', true),
('livraison', 'Politique de livraison', '> **Modèle à faire vérifier par un professionnel du droit avant la mise en ligne.** Ce texte est un modèle de départ : complétez les passages marqués « À COMPLÉTER » et vérifiez sa conformité avec la réglementation sénégalaise en vigueur.

# Politique de livraison

*Dernière mise à jour : [À COMPLÉTER : date de la dernière mise à jour]*

Cette page explique comment {{nom_boutique}} livre vos commandes. Elle complète les [conditions générales de vente](/conditions-generales-de-vente).

## 1. Zones desservies

Nous livrons dans les zones proposées lors de la commande. La liste des zones et les frais correspondants sont affichés **sur cette page et au moment de la commande**, avant sa validation.

[À COMPLÉTER : préciser les zones couvertes, ex. Dakar et banlieue, autres régions du Sénégal, et indiquer si des livraisons hors du Sénégal sont possibles]

Si votre adresse n''est pas couverte, contactez-nous avant de commander via la [page Contact](/contact) ou par WhatsApp au {{whatsapp}}.

## 2. Frais de livraison

Les frais de livraison dépendent de la zone choisie. Ils sont indiqués en francs CFA (FCFA) et ajoutés au total de la commande avant validation. Le montant affiché lors de la commande est celui qui s''applique.

[À COMPLÉTER : conditions éventuelles de livraison gratuite, ex. à partir d''un certain montant d''achat]

[À COMPLÉTER : préciser qui paie les frais en cas de seconde présentation ou de changement d''adresse demandé par le client]

## 3. Délais de livraison

Les délais sont **indicatifs** et courent à partir de la confirmation de la commande par la boutique et, pour les paiements Wave ou Orange Money, de la confirmation de la réception du paiement.

[À COMPLÉTER : délais de livraison par zone, ex. Dakar en 24 heures, régions en 48 à 72 heures]

[À COMPLÉTER : préciser les jours et horaires de livraison, ex. du lundi au samedi, hors jours fériés]

Des retards peuvent survenir pendant les périodes de forte demande (fêtes religieuses, Tabaski, Korité, Ramadan, fin d''année), en cas d''intempéries, de difficultés de circulation ou de tout événement indépendant de notre volonté. Nous vous prévenons dès que possible en cas de retard.

[À COMPLÉTER : préciser ce que le client peut faire en cas de retard important, ex. annulation et remboursement au-delà d''un certain délai]

Les produits importés ou provenant du Maroc peuvent nécessiter un délai supplémentaire lorsqu''ils ne sont pas en stock. Ce délai est indiqué sur la fiche produit ou communiqué avant la confirmation de la commande. [À COMPLÉTER : délai indicatif pour les produits sur commande]

## 4. Préparation et suivi de la commande

Après la validation de votre commande, une **référence de commande** vous est communiquée. Conservez-la : elle vous sera demandée pour tout suivi.

Nous vous contactons par téléphone ou WhatsApp pour confirmer la commande et organiser la livraison. Une conversation WhatsApp ne vaut pas, à elle seule, confirmation de commande.

## 5. Remise du colis

Le livreur vous contacte au numéro indiqué lors de la commande. Merci de veiller à ce que ce numéro soit joignable et que l''adresse soit précise (quartier, repères utiles).

Le paiement à la livraison n''est pas proposé : votre commande est réglée par Wave ou Orange Money avant son envoi.

[À COMPLÉTER : préciser si une autre personne peut réceptionner le colis à la place du client]

En cas d''absence ou si vous êtes injoignable, nous tenterons de reprogrammer la livraison. [À COMPLÉTER : nombre de tentatives et conséquences après échec, ex. annulation de la commande]

**Retrait** : [À COMPLÉTER : indiquer si le retrait est possible, où et à quelles conditions, ou supprimer ce paragraphe].

## 6. Vérification à la réception

Nous vous recommandons de vérifier votre colis en présence du livreur : nombre d''articles, état de l''emballage, conformité des produits.

En cas de colis endommagé, d''article manquant ou de produit non conforme, signalez-le immédiatement au livreur et contactez-nous [À COMPLÉTER : délai pour signaler un problème, ex. dans les 24 heures suivant la réception], avec votre référence de commande et, si possible, des photos.

## 7. Transfert des risques

[À COMPLÉTER : préciser le moment du transfert des risques, généralement la remise effective du colis au client ou à la personne désignée par lui]

## 8. Contact

Pour toute question sur une livraison :

- téléphone : {{telephone}} ;
- WhatsApp : {{whatsapp}} ;
- e-mail : {{email}} ;
- formulaire : [page Contact](/contact).

Voir aussi notre politique de [retours et remboursements](/retours-et-remboursements).
', true),
('mentions-legales', 'Mentions légales', '> **Modèle à faire vérifier par un professionnel du droit avant la mise en ligne.** Ce texte est un modèle de départ : complétez les passages marqués « À COMPLÉTER » et vérifiez sa conformité avec la réglementation sénégalaise en vigueur.

# Mentions légales

*Dernière mise à jour : [À COMPLÉTER : date de la dernière mise à jour]*

Conformément à la loi n° 2008-08 du 25 janvier 2008 sur les transactions électroniques, les informations suivantes sont portées à la connaissance des utilisateurs du site {{site_url}}.

## 1. Éditeur du site

- **Nom commercial** : {{nom_boutique}}
- **Raison sociale / nom de l''exploitant** : {{raison_sociale}}
- **Forme juridique** : {{forme_juridique}}
- **NINEA** : {{ninea}}
- **RCCM** : {{rccm}}
- **Adresse** : {{adresse}}
- **Téléphone** : {{telephone}}
- **WhatsApp** : {{whatsapp}}
- **E-mail** : {{email}}
- [À COMPLÉTER : capital social, si la forme juridique en comporte un]
- [À COMPLÉTER : régime fiscal ou numéro d''identification fiscale complémentaire, le cas échéant]

Le numéro RCCM correspond à l''immatriculation au Registre du Commerce et du Crédit Mobilier prévue par l''Acte uniforme OHADA relatif au droit commercial général. Le NINEA est le numéro d''identification national des entreprises et associations.

## 2. Directeur de la publication

{{responsable_publication}}

## 3. Hébergement

Le site est hébergé par :

- **Netlify, Inc.** — hébergement du site — États-Unis. [À COMPLÉTER : adresse postale et coordonnées de l''hébergeur, à vérifier sur le site de Netlify]
- **Supabase, Inc.** — base de données, authentification et stockage de fichiers — région d''hébergement : [À COMPLÉTER : région choisie]. [À COMPLÉTER : adresse postale et coordonnées, à vérifier sur le site de Supabase]

## 4. Activité

{{nom_boutique}} est une boutique en ligne basée à Dakar (Sénégal) proposant notamment des parfums, des produits de soin et des produits d''épicerie.

Les conditions de vente sont détaillées dans les [conditions générales de vente](/conditions-generales-de-vente).

## 5. Propriété intellectuelle

Les contenus du site (textes, photos, logos, visuels, mise en page) sont la propriété de {{raison_sociale}} ou de leurs auteurs respectifs et sont protégés par la législation applicable en matière de propriété intellectuelle. Toute reproduction ou réutilisation sans autorisation écrite préalable est interdite.

Les marques et noms de produits de tiers cités sur le site appartiennent à leurs titulaires respectifs. [À COMPLÉTER : préciser, si besoin, le statut des noms « Lasalmah » et « Ensembles chez Cathy » (marque déposée, partenariat, etc.)]

## 6. Données personnelles

Le traitement de vos données personnelles est décrit dans notre [politique de confidentialité](/confidentialite).

## 7. Responsabilité

Nous faisons notre possible pour que les informations présentes sur le site soient exactes et à jour. Des erreurs ou omissions peuvent toutefois survenir ; n''hésitez pas à nous les signaler.

Le site peut contenir des liens vers des sites tiers (par exemple WhatsApp, Wave ou Orange Money). Nous ne sommes pas responsables du contenu ni des pratiques de ces sites.

## 8. Contact

Pour toute question : {{email}} — {{telephone}} — [page Contact](/contact).

## 9. Droit applicable

Les présentes mentions légales sont soumises au droit sénégalais.
', true),
('retours-et-remboursements', 'Retours et remboursements', '> **Modèle à faire vérifier par un professionnel du droit avant la mise en ligne.** Ce texte est un modèle de départ : complétez les passages marqués « À COMPLÉTER » et vérifiez sa conformité avec la réglementation sénégalaise en vigueur.

# Retours et remboursements

*Dernière mise à jour : [À COMPLÉTER : date de la dernière mise à jour]*

Cette page décrit les conditions dans lesquelles vous pouvez retourner ou échanger un produit acheté chez {{nom_boutique}}. Elle complète les [conditions générales de vente](/conditions-generales-de-vente).

## 1. Produit défectueux, endommagé ou non conforme

Si vous recevez un produit endommagé, défectueux, différent de celui commandé ou ne correspondant pas à sa description, contactez-nous [À COMPLÉTER : délai pour signaler le problème, ex. dans les 24 ou 48 heures suivant la réception] en indiquant votre référence de commande et en joignant, si possible, des photos.

Après vérification, nous vous proposons, selon le cas et la disponibilité :

- le remplacement du produit ;
- l''échange contre un autre produit ;
- le remboursement du produit concerné.

Dans ce cas, [À COMPLÉTER : préciser qui prend en charge les frais de retour, normalement la boutique en cas de produit défectueux ou non conforme].

Ces dispositions s''appliquent sans préjudice des garanties légales dont vous bénéficiez en tant que consommateur.

## 2. Retour ou échange pour convenance personnelle

Si le produit ne vous convient pas (taille, couleur, goût), un retour ou un échange peut être possible aux conditions suivantes.

### 2.1 Délai

[À COMPLÉTER : délai de retour ou d''échange, ex. 48 heures ou 7 jours à compter de la réception — le site d''origine indiquait « Échange possible sous 48h »]

[À COMPLÉTER : préciser s''il s''agit uniquement d''un échange, d''un avoir, ou aussi d''un remboursement]

### 2.2 État du produit

Le produit doit être retourné :

- non porté, non lavé et non utilisé ;
- dans son état d''origine, avec ses étiquettes et son emballage lorsqu''il en a un ;
- accompagné de la référence de commande.

Nous nous réservons le droit de refuser un retour qui ne respecte pas ces conditions.

### 2.3 Frais de retour

[À COMPLÉTER : préciser qui paie les frais de retour pour un retour de convenance, et si les frais de livraison initiaux sont remboursés]

## 3. Produits exclus ou soumis à conditions particulières

### 3.1 Produits d''hygiène et cosmétiques

*Clause proposée, [À COMPLÉTER : confirmer ou modifier].* Pour des raisons d''hygiène et de sécurité, **ne peuvent être ni repris ni échangés** une fois ouverts ou descellés : les parfums, cosmétiques, savons, huiles et produits de soin, sauf s''ils sont défectueux ou non conformes à la livraison.

### 3.2 Articles de friperie (seconde main)

Les articles de friperie sont des articles d''occasion dont l''état est décrit sur chaque fiche produit. Les défauts ou traces d''usure mentionnés dans la description ne peuvent pas justifier un retour.

[À COMPLÉTER : conditions de retour spécifiques à la friperie, ex. échange uniquement, retour non accepté pour convenance personnelle, ou mêmes conditions que les articles neufs]

### 3.3 Autres exclusions

[À COMPLÉTER : autres produits exclus, ex. articles soldés, produits commandés spécialement ou personnalisés, tenues ajustées sur mesure]

## 4. Comment faire une demande

1. Contactez-nous par WhatsApp au {{whatsapp}}, par téléphone au {{telephone}}, par e-mail à {{email}} ou via la [page Contact](/contact).
2. Indiquez votre référence de commande, le produit concerné et le motif de la demande (avec photos si le produit est abîmé ou non conforme).
3. Attendez notre accord et nos instructions avant de renvoyer ou de déposer le produit.
4. Retournez le produit selon les modalités convenues : [À COMPLÉTER : modalités de retour, ex. dépôt à l''adresse de la boutique, récupération par un livreur].

Tout produit renvoyé sans accord préalable pourra être refusé.

## 5. Remboursement

Après réception et vérification du produit retourné, nous vous confirmons l''acceptation ou le refus du retour.

En cas d''acceptation :

- **mode de remboursement** : [À COMPLÉTER : ex. par Wave ou Orange Money au numéro utilisé pour le paiement, en espèces, ou sous forme d''avoir] ;
- **délai de remboursement** : [À COMPLÉTER : délai de remboursement après acceptation du retour, ex. 7 jours] ;
- **montant remboursé** : [À COMPLÉTER : préciser si les frais de livraison sont inclus selon le motif du retour].

## 6. Annulation d''une commande

Vous pouvez demander l''annulation d''une commande tant qu''elle n''a pas été expédiée, en nous contactant avec votre référence de commande. Si vous avez déjà payé et que l''annulation est acceptée, le remboursement est effectué selon les modalités de la section 5.

[À COMPLÉTER : conditions d''annulation une fois la commande expédiée ou pour les produits commandés spécialement]

## 7. Contact

Pour toute question : {{telephone}} — WhatsApp {{whatsapp}} — {{email}} — [page Contact](/contact).

Voir aussi notre [politique de livraison](/livraison).
', true)
on conflict (slug) do nothing;

commit;
