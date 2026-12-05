-- Byamashop — installation complète (migrations + contenu de démonstration).
-- À coller UNE SEULE FOIS dans Supabase › SQL Editor sur un projet neuf.

-- ===== 20261108000001_schema.sql =====
-- =====================================================================
-- Byamashop — schéma principal
-- Toutes les sommes sont des entiers en francs CFA (XOF, pas de centimes).
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
-- Utilitaires
-- ---------------------------------------------------------------------
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- ---------------------------------------------------------------------
-- Administrateurs (liés aux comptes Supabase Auth)
-- ---------------------------------------------------------------------
create table public.admin_users (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  email      text not null,
  role       text not null default 'owner' check (role in ('owner', 'staff')),
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

-- ---------------------------------------------------------------------
-- Catalogue
-- ---------------------------------------------------------------------
create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  slug        text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name        text not null check (char_length(name) between 1 and 80),
  description text not null default '' check (char_length(description) <= 600),
  image_url   text,
  sort_order  int  not null default 0,
  is_published boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.products (
  id                uuid primary key default gen_random_uuid(),
  slug              text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name              text not null check (char_length(name) between 2 and 140),
  category_id       uuid references public.categories (id) on delete set null,
  short_description text not null default '' check (char_length(short_description) <= 300),
  description       text not null default '' check (char_length(description) <= 5000),
  details           text not null default '' check (char_length(details) <= 3000),
  price             int  not null check (price >= 0 and price <= 100000000),
  compare_at_price  int  check (compare_at_price is null or compare_at_price > 0),
  status            text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  is_featured       boolean not null default false,
  is_new            boolean not null default false,
  condition_note    text check (condition_note is null or char_length(condition_note) <= 200),
  tags              text[] not null default '{}',
  option1_name      text not null default 'Taille' check (char_length(option1_name) <= 40),
  option2_name      text not null default 'Couleur' check (char_length(option2_name) <= 40),
  seo_title         text check (seo_title is null or char_length(seo_title) <= 120),
  seo_description   text check (seo_description is null or char_length(seo_description) <= 320),
  sort_order        int  not null default 0,
  is_demo           boolean not null default false,
  published_at      timestamptz,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index products_category_idx on public.products (category_id);
create index products_status_idx on public.products (status);

create table public.product_variants (
  id             uuid primary key default gen_random_uuid(),
  product_id     uuid not null references public.products (id) on delete cascade,
  sku            text check (sku is null or char_length(sku) <= 64),
  option1        text check (option1 is null or char_length(option1) <= 60),
  option2        text check (option2 is null or char_length(option2) <= 60),
  color_hex      text check (color_hex is null or color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  price_override int  check (price_override is null or (price_override >= 0 and price_override <= 100000000)),
  stock          int  not null default 0 check (stock >= 0),
  is_active      boolean not null default true,
  position       int  not null default 0,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index product_variants_product_idx on public.product_variants (product_id);
create unique index product_variants_sku_idx on public.product_variants (sku) where sku is not null;

create table public.product_images (
  id         uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  url        text not null check (char_length(url) <= 1000),
  thumb_url  text check (thumb_url is null or char_length(thumb_url) <= 1000),
  alt        text not null default '' check (char_length(alt) <= 200),
  width      int,
  height     int,
  position   int  not null default 0,
  storage_path text,
  created_at timestamptz not null default now()
);
create index product_images_product_idx on public.product_images (product_id, position);

create table public.collections (
  id           uuid primary key default gen_random_uuid(),
  slug         text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name         text not null check (char_length(name) between 1 and 80),
  description  text not null default '' check (char_length(description) <= 600),
  image_url    text,
  is_featured  boolean not null default false,
  is_published boolean not null default true,
  sort_order   int  not null default 0,
  is_demo      boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table public.collection_products (
  collection_id uuid not null references public.collections (id) on delete cascade,
  product_id    uuid not null references public.products (id) on delete cascade,
  position      int  not null default 0,
  primary key (collection_id, product_id)
);
create index collection_products_product_idx on public.collection_products (product_id);

-- Promotions en pourcentage, appliquées au moment du calcul du prix
create table public.promotions (
  id            uuid primary key default gen_random_uuid(),
  name          text not null check (char_length(name) between 1 and 80),
  percent_off   int  not null check (percent_off between 1 and 90),
  scope         text not null check (scope in ('all', 'category', 'collection', 'products')),
  category_id   uuid references public.categories (id) on delete cascade,
  collection_id uuid references public.collections (id) on delete cascade,
  product_ids   uuid[] not null default '{}',
  starts_at     timestamptz,
  ends_at       timestamptz,
  is_active     boolean not null default true,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (scope <> 'category' or category_id is not null),
  check (scope <> 'collection' or collection_id is not null),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);

-- ---------------------------------------------------------------------
-- Boutique : livraison, réglages, pages éditables
-- ---------------------------------------------------------------------
create table public.delivery_zones (
  id                     uuid primary key default gen_random_uuid(),
  name                   text not null check (char_length(name) between 1 and 80),
  description            text not null default '' check (char_length(description) <= 300),
  fee                    int  not null check (fee >= 0 and fee <= 1000000),
  free_from              int  check (free_from is null or free_from > 0),
  estimate               text not null default '' check (char_length(estimate) <= 80),
  is_pickup              boolean not null default false,
  is_active              boolean not null default true,
  sort_order             int  not null default 0,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now()
);

create table public.store_settings (
  id         int primary key default 1 check (id = 1),
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table public.pages (
  slug         text primary key check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  title        text not null check (char_length(title) between 1 and 120),
  body         text not null default '' check (char_length(body) <= 60000),
  is_published boolean not null default true,
  updated_at   timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Commandes
-- ---------------------------------------------------------------------
create table public.orders (
  id               uuid primary key default gen_random_uuid(),
  reference        text not null unique,
  idempotency_key  uuid not null unique,
  access_token     uuid not null default gen_random_uuid(),
  customer_name    text not null,
  customer_phone   text not null,
  customer_email   text,
  delivery_zone_id uuid references public.delivery_zones (id) on delete set null,
  delivery_zone_name text not null,
  delivery_address text not null,
  delivery_notes   text,
  customer_note    text,
  payment_method   text not null check (payment_method in ('wave', 'orange_money', 'cash_on_delivery')),
  payment_status   text not null default 'pending' check (payment_status in ('pending', 'paid', 'refunded', 'failed')),
  status           text not null default 'new' check (status in ('new', 'confirmed', 'preparing', 'ready', 'completed', 'cancelled')),
  delivery_status  text not null default 'pending' check (delivery_status in ('pending', 'in_transit', 'delivered', 'failed', 'returned')),
  subtotal         int  not null check (subtotal >= 0),
  discount_total   int  not null default 0 check (discount_total >= 0),
  delivery_fee     int  not null check (delivery_fee >= 0),
  total            int  not null check (total >= 0),
  currency         text not null default 'XOF',
  payment_reference text,
  admin_note       text,
  is_test          boolean not null default false,
  stock_released   boolean not null default false,
  paid_at          timestamptz,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index orders_created_idx on public.orders (created_at desc);
create index orders_phone_idx on public.orders (customer_phone, created_at desc);
create index orders_status_idx on public.orders (status);

create table public.order_items (
  id            uuid primary key default gen_random_uuid(),
  order_id      uuid not null references public.orders (id) on delete cascade,
  product_id    uuid references public.products (id) on delete set null,
  variant_id    uuid references public.product_variants (id) on delete set null,
  product_name  text not null,
  variant_label text,
  image_url     text,
  unit_price    int  not null check (unit_price >= 0),
  base_price    int  not null check (base_price >= 0),
  quantity      int  not null check (quantity between 1 and 99),
  line_total    int  not null check (line_total >= 0)
);
create index order_items_order_idx on public.order_items (order_id);
create index order_items_product_idx on public.order_items (product_id);

create table public.order_events (
  id         bigint generated always as identity primary key,
  order_id   uuid not null references public.orders (id) on delete cascade,
  kind       text not null,
  from_value text,
  to_value   text,
  note       text,
  actor      uuid,
  created_at timestamptz not null default now()
);
create index order_events_order_idx on public.order_events (order_id, created_at);

-- ---------------------------------------------------------------------
-- Messages, newsletter, limitation des abus
-- ---------------------------------------------------------------------
create table public.contact_messages (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  phone      text,
  email      text,
  subject    text not null default 'general',
  message    text not null,
  is_handled boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.newsletter_subscribers (
  id              uuid primary key default gen_random_uuid(),
  email           text not null unique,
  consent_text    text not null,
  source          text not null default 'site',
  created_at      timestamptz not null default now(),
  unsubscribed_at timestamptz
);

create table public.request_log (
  id         bigint generated always as identity primary key,
  kind       text not null,
  key        text not null,
  created_at timestamptz not null default now()
);
create index request_log_lookup_idx on public.request_log (kind, key, created_at desc);

-- ---------------------------------------------------------------------
-- Déclencheurs updated_at
-- ---------------------------------------------------------------------
create trigger categories_touch before update on public.categories for each row execute function public.touch_updated_at();
create trigger products_touch before update on public.products for each row execute function public.touch_updated_at();
create trigger product_variants_touch before update on public.product_variants for each row execute function public.touch_updated_at();
create trigger collections_touch before update on public.collections for each row execute function public.touch_updated_at();
create trigger promotions_touch before update on public.promotions for each row execute function public.touch_updated_at();
create trigger delivery_zones_touch before update on public.delivery_zones for each row execute function public.touch_updated_at();
create trigger store_settings_touch before update on public.store_settings for each row execute function public.touch_updated_at();
create trigger pages_touch before update on public.pages for each row execute function public.touch_updated_at();
create trigger orders_touch before update on public.orders for each row execute function public.touch_updated_at();

-- Date de première publication
create or replace function public.products_set_published_at()
returns trigger language plpgsql as $$
begin
  if new.status = 'published' and new.published_at is null then
    new.published_at := now();
  end if;
  return new;
end $$;
create trigger products_published_at before insert or update on public.products
  for each row execute function public.products_set_published_at();

insert into public.store_settings (id, data) values (1, '{}'::jsonb) on conflict do nothing;


-- ===== 20261108000002_security_and_functions.sql =====
-- =====================================================================
-- Byamashop — sécurité (RLS), droits d'accès et fonctions métier
-- =====================================================================

-- ---------------------------------------------------------------------
-- Activer la sécurité au niveau des lignes partout
-- ---------------------------------------------------------------------
alter table public.admin_users            enable row level security;
alter table public.categories             enable row level security;
alter table public.products               enable row level security;
alter table public.product_variants       enable row level security;
alter table public.product_images         enable row level security;
alter table public.collections            enable row level security;
alter table public.collection_products    enable row level security;
alter table public.promotions             enable row level security;
alter table public.delivery_zones         enable row level security;
alter table public.store_settings         enable row level security;
alter table public.pages                  enable row level security;
alter table public.orders                 enable row level security;
alter table public.order_items            enable row level security;
alter table public.order_events           enable row level security;
alter table public.contact_messages       enable row level security;
alter table public.newsletter_subscribers enable row level security;
alter table public.request_log            enable row level security;

-- ---------------------------------------------------------------------
-- Droits de base : on part de zéro puis on accorde le strict nécessaire
-- ---------------------------------------------------------------------
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;

grant usage on schema public to anon, authenticated;

-- Lecture publique du catalogue (filtrée par les politiques ci-dessous)
grant select on public.categories, public.products, public.product_variants, public.product_images,
  public.collections, public.collection_products, public.promotions, public.delivery_zones,
  public.store_settings, public.pages
  to anon, authenticated;

-- Écriture réservée aux administrateurs (contrôlée par RLS)
grant insert, update, delete on public.categories, public.products, public.product_variants,
  public.product_images, public.collections, public.collection_products, public.promotions,
  public.delivery_zones, public.pages
  to authenticated;
grant update on public.store_settings to authenticated;
grant select, update on public.orders to authenticated;
grant select on public.order_items, public.order_events to authenticated;
grant select, update, delete on public.contact_messages, public.newsletter_subscribers to authenticated;
grant select on public.admin_users to authenticated;

-- ---------------------------------------------------------------------
-- Politiques
-- ---------------------------------------------------------------------
create policy admin_users_self on public.admin_users for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy categories_read on public.categories for select
  using (is_published or public.is_admin());
create policy categories_admin on public.categories for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy products_read on public.products for select
  using (status = 'published' or public.is_admin());
create policy products_admin on public.products for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy variants_read on public.product_variants for select
  using (public.is_admin() or exists (
    select 1 from public.products p where p.id = product_id and p.status = 'published'));
create policy variants_admin on public.product_variants for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy images_read on public.product_images for select
  using (public.is_admin() or exists (
    select 1 from public.products p where p.id = product_id and p.status = 'published'));
create policy images_admin on public.product_images for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy collections_read on public.collections for select
  using (is_published or public.is_admin());
create policy collections_admin on public.collections for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy collection_products_read on public.collection_products for select using (true);
create policy collection_products_admin on public.collection_products for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy promotions_read on public.promotions for select
  using (public.is_admin() or (is_active and (starts_at is null or starts_at <= now()) and (ends_at is null or ends_at > now())));
create policy promotions_admin on public.promotions for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy zones_read on public.delivery_zones for select using (is_active or public.is_admin());
create policy zones_admin on public.delivery_zones for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy settings_read on public.store_settings for select using (true);
create policy settings_admin on public.store_settings for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy pages_read on public.pages for select using (is_published or public.is_admin());
create policy pages_admin on public.pages for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Commandes : aucune lecture publique. Les clients consultent leur commande
-- uniquement via get_order_status(reference, jeton secret).
create policy orders_admin_read on public.orders for select to authenticated using (public.is_admin());
create policy orders_admin_update on public.orders for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy order_items_admin on public.order_items for select to authenticated using (public.is_admin());
create policy order_events_admin on public.order_events for select to authenticated using (public.is_admin());

create policy contact_admin on public.contact_messages for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy newsletter_admin on public.newsletter_subscribers for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
-- request_log : aucune politique => inaccessible hors fonctions SECURITY DEFINER

-- Empêche un administrateur de modifier les montants d'une commande via l'API :
-- seuls les statuts, notes et le marqueur de test sont modifiables.
create or replace function public.orders_guard_update()
returns trigger language plpgsql as $$
begin
  if current_setting('byamashop.internal', true) = 'on' then
    return new;
  end if;
  if new.reference <> old.reference or new.idempotency_key <> old.idempotency_key
     or new.access_token <> old.access_token
     or new.subtotal <> old.subtotal or new.delivery_fee <> old.delivery_fee
     or new.total <> old.total or new.discount_total <> old.discount_total
     or new.status <> old.status or new.payment_status <> old.payment_status
     or new.delivery_status <> old.delivery_status or new.stock_released <> old.stock_released
     or new.created_at <> old.created_at then
    raise exception 'Utilisez admin_update_order pour modifier une commande' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger orders_guard before update on public.orders
  for each row execute function public.orders_guard_update();

-- ---------------------------------------------------------------------
-- Prix : promotions actives et prix unitaire effectif
-- (logique identique à src/lib/pricing.ts — testée des deux côtés)
-- ---------------------------------------------------------------------
create or replace function public.product_discount_percent(p_product_id uuid)
returns int language sql stable security definer set search_path = public as $$
  select coalesce(max(pr.percent_off), 0)::int
  from public.promotions pr
  join public.products p on p.id = p_product_id
  where pr.is_active
    and (pr.starts_at is null or pr.starts_at <= now())
    and (pr.ends_at is null or pr.ends_at > now())
    and (
      pr.scope = 'all'
      or (pr.scope = 'category' and pr.category_id = p.category_id)
      or (pr.scope = 'products' and p_product_id = any (pr.product_ids))
      or (pr.scope = 'collection' and exists (
            select 1 from public.collection_products cp
            where cp.collection_id = pr.collection_id and cp.product_id = p_product_id))
    );
$$;

create or replace function public.apply_discount(p_base int, p_percent int)
returns int language sql immutable as $$
  select case when p_percent <= 0 then p_base
              else (round(p_base::numeric * (100 - p_percent) / 100 / 5) * 5)::int end;
$$;

-- ---------------------------------------------------------------------
-- Limitation des abus
-- ---------------------------------------------------------------------
create or replace function public.client_ip()
returns text language plpgsql stable as $$
declare
  h json;
begin
  begin
    h := current_setting('request.headers', true)::json;
  exception when others then
    return 'unknown';
  end;
  if h is null then return 'unknown'; end if;
  return coalesce(
    h ->> 'cf-connecting-ip',
    h ->> 'x-real-ip',
    split_part(coalesce(h ->> 'x-forwarded-for', ''), ',', 1),
    'unknown');
end $$;

create or replace function public.hit_rate_limit(p_kind text, p_key text, p_max int, p_window interval)
returns void language plpgsql security definer set search_path = public as $$
declare
  n int;
begin
  if p_key is null or p_key = '' or p_key = 'unknown' then
    return;
  end if;
  select count(*) into n from public.request_log
    where kind = p_kind and key = p_key and created_at > now() - p_window;
  if n >= p_max then
    raise exception 'RATE_LIMITED' using errcode = 'P0001',
      hint = 'Trop de tentatives. Merci de patienter quelques minutes.';
  end if;
  insert into public.request_log (kind, key) values (p_kind, p_key);
  -- ménage opportuniste
  delete from public.request_log where created_at < now() - interval '2 days';
end $$;

-- ---------------------------------------------------------------------
-- Téléphone : normalisation (Sénégal par défaut)
-- ---------------------------------------------------------------------
create or replace function public.normalize_phone(p text)
returns text language plpgsql immutable as $$
declare
  d text := regexp_replace(coalesce(p, ''), '[^0-9+]', '', 'g');
begin
  if d like '00%' then d := '+' || substr(d, 3); end if;
  if d ~ '^[0-9]{9}$' then d := '+221' || d; end if;
  if d ~ '^221[0-9]{9}$' then d := '+' || d; end if;
  if d !~ '^\+[0-9]{8,15}$' then return null; end if;
  return d;
end $$;

-- ---------------------------------------------------------------------
-- Référence de commande lisible : BY-AAMMJJ-XXXX
-- ---------------------------------------------------------------------
create or replace function public.new_order_reference()
returns text language plpgsql volatile as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  ref text;
  i int;
begin
  loop
    ref := 'BY-' || to_char(now() at time zone 'Africa/Dakar', 'YYMMDD') || '-';
    for i in 1..4 loop
      ref := ref || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    exit when not exists (select 1 from public.orders where reference = ref);
  end loop;
  return ref;
end $$;

-- ---------------------------------------------------------------------
-- Passage de commande — SEUL point d'entrée pour créer une commande.
-- Recalcule tous les prix côté serveur, vérifie et réserve le stock,
-- empêche les doublons grâce à la clé d'idempotence.
-- ---------------------------------------------------------------------
create or replace function public.place_order(payload jsonb)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_key       uuid;
  v_existing  public.orders%rowtype;
  v_name      text := btrim(coalesce(payload #>> '{customer,name}', ''));
  v_phone     text := public.normalize_phone(payload #>> '{customer,phone}');
  v_email     text := nullif(lower(btrim(coalesce(payload #>> '{customer,email}', ''))), '');
  v_address   text := btrim(coalesce(payload #>> '{delivery,address}', ''));
  v_dnotes    text := nullif(btrim(coalesce(payload #>> '{delivery,notes}', '')), '');
  v_note      text := nullif(btrim(coalesce(payload ->> 'note', '')), '');
  v_method    text := payload ->> 'payment_method';
  v_zone      public.delivery_zones%rowtype;
  v_settings  jsonb;
  v_item      jsonb;
  v_lines     jsonb := '[]'::jsonb;
  v_variant   record;
  v_qty       int;
  v_pct       int;
  v_base      int;
  v_unit      int;
  v_subtotal  int := 0;
  v_discount  int := 0;
  v_fee       int;
  v_order_id  uuid;
  v_ref       text;
  v_token     uuid;
  v_missing   jsonb := '[]'::jsonb;
  v_label     text;
  v_image     text;
begin
  -- Pot de miel anti-robots
  if coalesce(payload ->> 'website', '') <> '' then
    raise exception 'INVALID_REQUEST' using errcode = 'P0001';
  end if;

  begin
    v_key := (payload ->> 'idempotency_key')::uuid;
  exception when others then
    v_key := null;
  end;
  if v_key is null then
    raise exception 'INVALID_REQUEST' using errcode = 'P0001', hint = 'Clé de commande manquante.';
  end if;

  -- Commande déjà enregistrée avec cette clé : on renvoie la même (pas de doublon)
  select * into v_existing from public.orders where idempotency_key = v_key;
  if found then
    return jsonb_build_object('reference', v_existing.reference, 'access_token', v_existing.access_token,
      'total', v_existing.total, 'duplicate', true);
  end if;

  -- Validation des champs
  if char_length(v_name) < 2 or char_length(v_name) > 120 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'customer.name', hint = 'Indiquez votre nom complet.';
  end if;
  if v_phone is null then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'customer.phone', hint = 'Numéro de téléphone invalide.';
  end if;
  if v_email is not null and (char_length(v_email) > 200 or v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$') then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'customer.email', hint = 'Adresse e-mail invalide.';
  end if;
  if char_length(v_address) > 300 or char_length(coalesce(v_dnotes, '')) > 500 or char_length(coalesce(v_note, '')) > 1000 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'delivery', hint = 'Texte trop long.';
  end if;
  if coalesce((payload ->> 'accept_terms')::boolean, false) is not true then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'accept_terms', hint = 'Veuillez accepter les conditions générales de vente.';
  end if;

  select * into v_zone from public.delivery_zones
    where id = nullif(payload #>> '{delivery,zone_id}', '')::uuid and is_active;
  if not found then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'delivery.zone_id', hint = 'Zone de livraison invalide.';
  end if;
  if not v_zone.is_pickup and char_length(v_address) < 4 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'delivery.address', hint = 'Indiquez votre adresse de livraison.';
  end if;

  select data into v_settings from public.store_settings where id = 1;
  if v_method is null or v_method not in ('wave', 'orange_money', 'cash_on_delivery')
     or coalesce((v_settings #>> array['payments', v_method, 'enabled'])::boolean, false) is not true then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'payment_method', hint = 'Moyen de paiement indisponible.';
  end if;

  if jsonb_typeof(payload -> 'items') <> 'array'
     or jsonb_array_length(payload -> 'items') = 0
     or jsonb_array_length(payload -> 'items') > 50 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'items', hint = 'Votre panier est vide.';
  end if;

  -- Limitation des abus : par téléphone et par adresse IP
  perform public.hit_rate_limit('order_phone', v_phone, 5, interval '1 hour');
  perform public.hit_rate_limit('order_ip', public.client_ip(), 15, interval '1 hour');

  -- Création de la commande (les montants sont complétés plus bas)
  v_ref := public.new_order_reference();
  begin
    insert into public.orders (reference, idempotency_key, customer_name, customer_phone, customer_email,
      delivery_zone_id, delivery_zone_name, delivery_address, delivery_notes, customer_note,
      payment_method, subtotal, delivery_fee, total, delivery_status)
    values (v_ref, v_key, v_name, v_phone, v_email, v_zone.id, v_zone.name,
      case when v_zone.is_pickup and v_address = '' then 'Retrait' else v_address end,
      v_dnotes, v_note, v_method, 0, 0, 0, 'pending')
    returning id, access_token into v_order_id, v_token;
  exception when unique_violation then
    -- Double envoi simultané : renvoyer la commande déjà créée
    select * into v_existing from public.orders where idempotency_key = v_key;
    return jsonb_build_object('reference', v_existing.reference, 'access_token', v_existing.access_token,
      'total', v_existing.total, 'duplicate', true);
  end;

  -- Lignes : regroupe les variantes identiques, verrouille le stock dans un ordre stable
  for v_item in
    select jsonb_build_object('variant_id', x.variant_id, 'quantity', sum(x.quantity))
    from (
      select (e ->> 'variant_id')::uuid as variant_id,
             greatest(0, least(99, coalesce((e ->> 'quantity')::int, 0))) as quantity
      from jsonb_array_elements(payload -> 'items') e
    ) x
    group by x.variant_id
    order by x.variant_id
  loop
    v_qty := (v_item ->> 'quantity')::int;
    if v_qty < 1 or v_qty > 99 then
      raise exception 'VALIDATION' using errcode = 'P0001', detail = 'items.quantity', hint = 'Quantité invalide.';
    end if;

    select v.id, v.product_id, v.option1, v.option2, v.price_override, v.stock, v.is_active,
           p.name as product_name, p.price, p.status, p.option1_name, p.option2_name
      into v_variant
      from public.product_variants v
      join public.products p on p.id = v.product_id
      where v.id = (v_item ->> 'variant_id')::uuid
      for update of v;

    if not found or v_variant.status <> 'published' or not v_variant.is_active then
      v_missing := v_missing || jsonb_build_object('variant_id', v_item ->> 'variant_id', 'available', 0);
      continue;
    end if;
    if v_variant.stock < v_qty then
      v_missing := v_missing || jsonb_build_object('variant_id', v_variant.id, 'available', v_variant.stock);
      continue;
    end if;

    v_base := coalesce(v_variant.price_override, v_variant.price);
    v_pct  := public.product_discount_percent(v_variant.product_id);
    v_unit := public.apply_discount(v_base, v_pct);

    v_label := nullif(concat_ws(' · ',
      case when v_variant.option1 is not null then v_variant.option1_name || ' : ' || v_variant.option1 end,
      case when v_variant.option2 is not null then v_variant.option2_name || ' : ' || v_variant.option2 end), '');
    select url into v_image from public.product_images
      where product_id = v_variant.product_id order by position limit 1;

    update public.product_variants set stock = stock - v_qty where id = v_variant.id;

    insert into public.order_items (order_id, product_id, variant_id, product_name, variant_label, image_url,
      unit_price, base_price, quantity, line_total)
    values (v_order_id, v_variant.product_id, v_variant.id, v_variant.product_name, v_label, v_image,
      v_unit, v_base, v_qty, v_unit * v_qty);

    v_subtotal := v_subtotal + v_unit * v_qty;
    v_discount := v_discount + (v_base - v_unit) * v_qty;
  end loop;

  if jsonb_array_length(v_missing) > 0 then
    -- annule tout (commande + décréments de stock) et informe le client
    raise exception 'OUT_OF_STOCK' using errcode = 'P0001', detail = v_missing::text,
      hint = 'Certains articles ne sont plus disponibles dans la quantité demandée.';
  end if;

  v_fee := case when v_zone.free_from is not null and v_subtotal >= v_zone.free_from then 0 else v_zone.fee end;

  perform set_config('byamashop.internal', 'on', true);
  update public.orders
    set subtotal = v_subtotal, discount_total = v_discount, delivery_fee = v_fee, total = v_subtotal + v_fee
    where id = v_order_id;
  perform set_config('byamashop.internal', 'off', true);

  insert into public.order_events (order_id, kind, to_value, note)
    values (v_order_id, 'created', 'new', 'Commande passée sur le site');

  return jsonb_build_object('reference', v_ref, 'access_token', v_token,
    'total', v_subtotal + v_fee, 'duplicate', false);
end $$;

-- ---------------------------------------------------------------------
-- Suivi de commande côté client (référence + jeton secret obligatoires)
-- ---------------------------------------------------------------------
create or replace function public.get_order_status(p_reference text, p_token uuid)
returns jsonb
language plpgsql stable security definer set search_path = public
as $$
declare
  o public.orders%rowtype;
begin
  select * into o from public.orders where reference = upper(btrim(p_reference)) and access_token = p_token;
  if not found then
    return null;
  end if;
  return jsonb_build_object(
    'reference', o.reference,
    'created_at', o.created_at,
    'customer_name', o.customer_name,
    'customer_phone', o.customer_phone,
    'delivery_zone_name', o.delivery_zone_name,
    'delivery_address', o.delivery_address,
    'payment_method', o.payment_method,
    'payment_status', o.payment_status,
    'status', o.status,
    'delivery_status', o.delivery_status,
    'subtotal', o.subtotal,
    'discount_total', o.discount_total,
    'delivery_fee', o.delivery_fee,
    'total', o.total,
    'items', coalesce((
      select jsonb_agg(jsonb_build_object(
        'product_name', i.product_name, 'variant_label', i.variant_label, 'image_url', i.image_url,
        'unit_price', i.unit_price, 'quantity', i.quantity, 'line_total', i.line_total) order by i.product_name)
      from public.order_items i where i.order_id = o.id), '[]'::jsonb)
  );
end $$;

-- ---------------------------------------------------------------------
-- Administration des commandes : changements de statut tracés
-- ---------------------------------------------------------------------
create or replace function public.admin_update_order(
  p_order_id uuid,
  p_status text default null,
  p_payment_status text default null,
  p_delivery_status text default null,
  p_note text default null,
  p_payment_reference text default null
)
returns public.orders
language plpgsql security definer set search_path = public
as $$
declare
  o public.orders%rowtype;
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select * into o from public.orders where id = p_order_id for update;
  if not found then
    raise exception 'NOT_FOUND' using errcode = 'P0001';
  end if;

  perform set_config('byamashop.internal', 'on', true);

  if p_status is not null and p_status <> o.status then
    if p_status not in ('new', 'confirmed', 'preparing', 'ready', 'completed', 'cancelled') then
      raise exception 'VALIDATION' using errcode = 'P0001', detail = 'status';
    end if;
    if o.status = 'cancelled' then
      raise exception 'VALIDATION' using errcode = 'P0001', detail = 'status',
        hint = 'Une commande annulée ne peut pas être réactivée. Créez une nouvelle commande.';
    end if;
    if p_status = 'cancelled' and not o.stock_released then
      -- remise en stock des articles réservés
      update public.product_variants v
        set stock = v.stock + i.quantity
        from public.order_items i
        where i.order_id = o.id and i.variant_id = v.id;
      update public.orders set stock_released = true where id = o.id;
      insert into public.order_events (order_id, kind, note, actor)
        values (o.id, 'stock_released', 'Articles remis en stock', auth.uid());
    end if;
    update public.orders set status = p_status where id = o.id;
    insert into public.order_events (order_id, kind, from_value, to_value, actor)
      values (o.id, 'status', o.status, p_status, auth.uid());
  end if;

  if p_payment_status is not null and p_payment_status <> o.payment_status then
    if p_payment_status not in ('pending', 'paid', 'refunded', 'failed') then
      raise exception 'VALIDATION' using errcode = 'P0001', detail = 'payment_status';
    end if;
    update public.orders
      set payment_status = p_payment_status,
          paid_at = case when p_payment_status = 'paid' then coalesce(paid_at, now()) else paid_at end
      where id = o.id;
    insert into public.order_events (order_id, kind, from_value, to_value, actor)
      values (o.id, 'payment', o.payment_status, p_payment_status, auth.uid());
  end if;

  if p_delivery_status is not null and p_delivery_status <> o.delivery_status then
    if p_delivery_status not in ('pending', 'in_transit', 'delivered', 'failed', 'returned') then
      raise exception 'VALIDATION' using errcode = 'P0001', detail = 'delivery_status';
    end if;
    update public.orders set delivery_status = p_delivery_status where id = o.id;
    insert into public.order_events (order_id, kind, from_value, to_value, actor)
      values (o.id, 'delivery', o.delivery_status, p_delivery_status, auth.uid());
  end if;

  if p_payment_reference is not null then
    update public.orders set payment_reference = nullif(btrim(p_payment_reference), '') where id = o.id;
  end if;

  if p_note is not null and btrim(p_note) <> '' then
    insert into public.order_events (order_id, kind, note, actor)
      values (o.id, 'note', left(btrim(p_note), 1000), auth.uid());
  end if;

  perform set_config('byamashop.internal', 'off', true);

  select * into o from public.orders where id = p_order_id;
  return o;
end $$;

-- ---------------------------------------------------------------------
-- Tableau de bord : uniquement des données réelles (commandes de test exclues)
-- ---------------------------------------------------------------------
create or replace function public.admin_dashboard(p_days int default 30)
returns jsonb
language plpgsql stable security definer set search_path = public
as $$
declare
  since timestamptz := now() - make_interval(days => greatest(1, least(p_days, 3650)));
  low_threshold int;
  result jsonb;
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select coalesce((data ->> 'low_stock_threshold')::int, 3) into low_threshold from public.store_settings where id = 1;

  select jsonb_build_object(
    'period_days', p_days,
    'orders_received', (select count(*) from public.orders where not is_test and created_at >= since),
    'orders_cancelled', (select count(*) from public.orders where not is_test and created_at >= since and status = 'cancelled'),
    'confirmed_sales', (select count(*) from public.orders where not is_test and created_at >= since and payment_status = 'paid' and status <> 'cancelled'),
    'revenue', (select coalesce(sum(total), 0) from public.orders where not is_test and created_at >= since and payment_status = 'paid' and status <> 'cancelled'),
    'pending_value', (select coalesce(sum(total), 0) from public.orders where not is_test and created_at >= since and payment_status = 'pending' and status <> 'cancelled'),
    'awaiting_action', (select count(*) from public.orders where not is_test and status not in ('completed', 'cancelled')
                          and (status = 'new' or payment_status = 'pending')),
    'total_real_orders', (select count(*) from public.orders where not is_test),
    'popular_products', coalesce((
      select jsonb_agg(t) from (
        select i.product_id, max(i.product_name) as name, sum(i.quantity)::int as quantity, sum(i.line_total)::int as amount
        from public.order_items i join public.orders o on o.id = i.order_id
        where not o.is_test and o.status <> 'cancelled' and o.created_at >= since
        group by i.product_id order by sum(i.quantity) desc limit 5) t), '[]'::jsonb),
    'low_stock', coalesce((
      select jsonb_agg(t) from (
        select v.id as variant_id, p.id as product_id, p.name, p.is_demo,
               nullif(concat_ws(' · ', v.option1, v.option2), '') as variant, v.stock
        from public.product_variants v join public.products p on p.id = v.product_id
        where p.status = 'published' and v.is_active and v.stock <= low_threshold
        order by v.stock asc, p.name limit 20) t), '[]'::jsonb),
    'daily', coalesce((
      select jsonb_agg(t order by t.day) from (
        select to_char(date_trunc('day', created_at at time zone 'Africa/Dakar'), 'YYYY-MM-DD') as day,
               count(*)::int as orders,
               coalesce(sum(total) filter (where payment_status = 'paid'), 0)::int as paid_revenue
        from public.orders
        where not is_test and status <> 'cancelled' and created_at >= since
        group by 1) t), '[]'::jsonb)
  ) into result;
  return result;
end $$;

-- ---------------------------------------------------------------------
-- Formulaires publics : contact et newsletter (avec limitation d'abus)
-- ---------------------------------------------------------------------
create or replace function public.submit_contact_message(payload jsonb)
returns boolean
language plpgsql security definer set search_path = public
as $$
declare
  v_name text := btrim(coalesce(payload ->> 'name', ''));
  v_phone text := nullif(btrim(coalesce(payload ->> 'phone', '')), '');
  v_email text := nullif(lower(btrim(coalesce(payload ->> 'email', ''))), '');
  v_subject text := coalesce(nullif(payload ->> 'subject', ''), 'general');
  v_message text := btrim(coalesce(payload ->> 'message', ''));
begin
  if coalesce(payload ->> 'website', '') <> '' then
    return true; -- robot : on ignore silencieusement
  end if;
  if char_length(v_name) < 2 or char_length(v_name) > 120 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'name', hint = 'Indiquez votre nom.';
  end if;
  if v_phone is null and v_email is null then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'phone', hint = 'Indiquez un téléphone ou un e-mail pour que nous puissions vous répondre.';
  end if;
  if v_phone is not null and public.normalize_phone(v_phone) is null then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'phone', hint = 'Numéro de téléphone invalide.';
  end if;
  if v_email is not null and (char_length(v_email) > 200 or v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$') then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'email', hint = 'Adresse e-mail invalide.';
  end if;
  if v_subject not in ('general', 'commande', 'gros', 'produit', 'autre') then
    v_subject := 'general';
  end if;
  if char_length(v_message) < 5 or char_length(v_message) > 3000 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'message', hint = 'Votre message doit contenir entre 5 et 3000 caractères.';
  end if;
  perform public.hit_rate_limit('contact_ip', public.client_ip(), 5, interval '1 hour');
  insert into public.contact_messages (name, phone, email, subject, message)
    values (v_name, public.normalize_phone(v_phone), v_email, v_subject, v_message);
  return true;
end $$;

create or replace function public.subscribe_newsletter(p_email text, p_consent boolean, p_website text default '')
returns boolean
language plpgsql security definer set search_path = public
as $$
declare
  v_email text := lower(btrim(coalesce(p_email, '')));
begin
  if coalesce(p_website, '') <> '' then
    return true;
  end if;
  if not coalesce(p_consent, false) then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'consent', hint = 'Merci de cocher la case de consentement.';
  end if;
  if char_length(v_email) > 200 or v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'email', hint = 'Adresse e-mail invalide.';
  end if;
  perform public.hit_rate_limit('newsletter_ip', public.client_ip(), 10, interval '1 hour');
  insert into public.newsletter_subscribers (email, consent_text)
    values (v_email, 'J''accepte de recevoir les actualités et offres de la boutique par e-mail. Désinscription possible à tout moment.')
    on conflict (email) do update set unsubscribed_at = null;
  return true;
end $$;

-- ---------------------------------------------------------------------
-- Remplacement du catalogue de démonstration
-- ---------------------------------------------------------------------
create or replace function public.admin_remove_demo_content()
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  n_products int;
  n_collections int;
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  -- les commandes conservent leurs lignes (nom, prix) : la suppression est sans risque
  delete from public.products where is_demo;
  get diagnostics n_products = row_count;
  delete from public.collections where is_demo;
  get diagnostics n_collections = row_count;
  return jsonb_build_object('products', n_products, 'collections', n_collections);
end $$;

-- Ajout d'un administrateur par adresse e-mail (à lancer dans l'éditeur SQL de Supabase)
create or replace function public.grant_admin(p_email text, p_role text default 'owner')
returns text
language plpgsql security definer set search_path = public
as $$
declare
  uid uuid;
begin
  select id into uid from auth.users where lower(email) = lower(btrim(p_email));
  if uid is null then
    return 'Aucun compte trouvé pour ' || p_email || '. Créez d''abord l''utilisateur dans Authentication > Users.';
  end if;
  insert into public.admin_users (user_id, email, role) values (uid, lower(btrim(p_email)), p_role)
    on conflict (user_id) do update set role = excluded.role;
  return 'Accès administrateur accordé à ' || p_email;
end $$;


-- ---------------------------------------------------------------------
-- Enregistrement d'un produit complet (fiche + variantes + photos) en une
-- seule transaction : tout est enregistré, ou rien.
-- ---------------------------------------------------------------------
create or replace function public.admin_save_product(payload jsonb)
returns uuid
language plpgsql security definer set search_path = public
as $$
declare
  r      public.products;
  v_id   uuid;
  v      jsonb;
  vr     public.product_variants;
  img    jsonb;
  ir     public.product_images;
  keep   uuid[];
  pos    int;
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if jsonb_typeof(payload -> 'variants') <> 'array' or jsonb_array_length(payload -> 'variants') = 0 then
    raise exception 'VALIDATION' using errcode = 'P0001', detail = 'variants', hint = 'Ajoutez au moins une variante (même sans taille ni couleur).';
  end if;

  r := jsonb_populate_record(null::public.products, payload -> 'product');
  v_id := r.id;

  if v_id is null then
    insert into public.products (slug, name, category_id, short_description, description, details, price,
      compare_at_price, status, is_featured, is_new, condition_note, tags, option1_name, option2_name,
      seo_title, seo_description, sort_order, is_demo)
    values (r.slug, r.name, r.category_id, coalesce(r.short_description, ''), coalesce(r.description, ''),
      coalesce(r.details, ''), r.price, r.compare_at_price, coalesce(r.status, 'draft'), coalesce(r.is_featured, false),
      coalesce(r.is_new, false), r.condition_note, coalesce(r.tags, '{}'), coalesce(r.option1_name, 'Taille'),
      coalesce(r.option2_name, 'Couleur'), r.seo_title, r.seo_description, coalesce(r.sort_order, 0), coalesce(r.is_demo, false))
    returning id into v_id;
  else
    update public.products set
      slug = r.slug, name = r.name, category_id = r.category_id,
      short_description = coalesce(r.short_description, ''), description = coalesce(r.description, ''),
      details = coalesce(r.details, ''), price = r.price, compare_at_price = r.compare_at_price,
      status = coalesce(r.status, 'draft'), is_featured = coalesce(r.is_featured, false),
      is_new = coalesce(r.is_new, false), condition_note = r.condition_note, tags = coalesce(r.tags, '{}'),
      option1_name = coalesce(r.option1_name, 'Taille'), option2_name = coalesce(r.option2_name, 'Couleur'),
      seo_title = r.seo_title, seo_description = r.seo_description, sort_order = coalesce(r.sort_order, 0),
      is_demo = coalesce(r.is_demo, false)
    where id = v_id;
    if not found then
      raise exception 'NOT_FOUND' using errcode = 'P0001';
    end if;
  end if;

  -- Variantes
  keep := array(select (e ->> 'id')::uuid from jsonb_array_elements(payload -> 'variants') e
                where nullif(e ->> 'id', '') is not null);
  delete from public.product_variants where product_id = v_id and not (id = any (keep));
  pos := 0;
  for v in select * from jsonb_array_elements(payload -> 'variants') loop
    vr := jsonb_populate_record(null::public.product_variants, v);
    if vr.id is not null then
      update public.product_variants set sku = nullif(vr.sku, ''), option1 = nullif(vr.option1, ''),
        option2 = nullif(vr.option2, ''), color_hex = nullif(vr.color_hex, ''), price_override = vr.price_override,
        stock = coalesce(vr.stock, 0), is_active = coalesce(vr.is_active, true), position = pos
      where id = vr.id and product_id = v_id;
      if not found then
        raise exception 'VALIDATION' using errcode = 'P0001', detail = 'variants', hint = 'Variante inconnue.';
      end if;
    else
      insert into public.product_variants (product_id, sku, option1, option2, color_hex, price_override, stock, is_active, position)
      values (v_id, nullif(vr.sku, ''), nullif(vr.option1, ''), nullif(vr.option2, ''), nullif(vr.color_hex, ''),
        vr.price_override, coalesce(vr.stock, 0), coalesce(vr.is_active, true), pos);
    end if;
    pos := pos + 1;
  end loop;

  -- Photos
  keep := array(select (e ->> 'id')::uuid from jsonb_array_elements(coalesce(payload -> 'images', '[]')) e
                where nullif(e ->> 'id', '') is not null);
  delete from public.product_images where product_id = v_id and not (id = any (keep));
  pos := 0;
  for img in select * from jsonb_array_elements(coalesce(payload -> 'images', '[]')) loop
    ir := jsonb_populate_record(null::public.product_images, img);
    if ir.id is not null then
      update public.product_images set url = ir.url, thumb_url = ir.thumb_url, alt = coalesce(ir.alt, ''),
        width = ir.width, height = ir.height, storage_path = ir.storage_path, position = pos
      where id = ir.id and product_id = v_id;
    else
      insert into public.product_images (product_id, url, thumb_url, alt, width, height, storage_path, position)
      values (v_id, ir.url, ir.thumb_url, coalesce(ir.alt, ''), ir.width, ir.height, ir.storage_path, pos);
    end if;
    pos := pos + 1;
  end loop;

  return v_id;
end $$;

-- ---------------------------------------------------------------------
-- Droits d'exécution des fonctions
-- ---------------------------------------------------------------------
revoke execute on all functions in schema public from public, anon, authenticated;
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.place_order(jsonb) to anon, authenticated;
grant execute on function public.get_order_status(text, uuid) to anon, authenticated;
grant execute on function public.submit_contact_message(jsonb) to anon, authenticated;
grant execute on function public.subscribe_newsletter(text, boolean, text) to anon, authenticated;
grant execute on function public.product_discount_percent(uuid) to anon, authenticated;
grant execute on function public.apply_discount(int, int) to anon, authenticated;
grant execute on function public.admin_update_order(uuid, text, text, text, text, text) to authenticated;
grant execute on function public.admin_dashboard(int) to authenticated;
grant execute on function public.admin_remove_demo_content() to authenticated;
grant execute on function public.admin_save_product(jsonb) to authenticated;
-- grant_admin : volontairement non exposée à l'API (éditeur SQL uniquement)
-- Les fonctions de déclencheur et utilitaires internes restent non exécutables via l'API.


-- ===== 20261108000003_storage.sql =====
-- =====================================================================
-- Byamashop — stockage des photos produits (Supabase Storage)
-- Lecture publique, écriture réservée aux administrateurs.
-- =====================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880,
        array['image/webp', 'image/jpeg', 'image/png', 'image/avif'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

create policy "product_images_public_read" on storage.objects for select
  using (bucket_id = 'product-images');

create policy "product_images_admin_insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'product-images' and public.is_admin());

create policy "product_images_admin_update" on storage.objects for update to authenticated
  using (bucket_id = 'product-images' and public.is_admin())
  with check (bucket_id = 'product-images' and public.is_admin());

create policy "product_images_admin_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'product-images' and public.is_admin());


-- ===== 20261108000004_payment_provider.sql =====
-- =====================================================================
-- Byamashop — confirmation de paiement par un prestataire (Wave…)
-- Appelée UNIQUEMENT côté serveur (fonction Netlify) avec la clé service_role,
-- après vérification de la signature du webhook. Jamais exposée aux visiteurs.
-- =====================================================================
create or replace function public.confirm_provider_payment(
  p_reference text, p_amount int, p_currency text, p_provider text, p_provider_ref text
)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  o public.orders%rowtype;
begin
  select * into o from public.orders where reference = p_reference for update;
  if not found then
    return jsonb_build_object('ok', false, 'reason', 'unknown_order');
  end if;
  if o.status = 'cancelled' then
    return jsonb_build_object('ok', false, 'reason', 'order_cancelled');
  end if;
  if upper(coalesce(p_currency, '')) <> 'XOF' or p_amount <> o.total then
    insert into public.order_events (order_id, kind, note)
      values (o.id, 'note', format('Paiement %s reçu mais montant/devise incohérent (%s %s, attendu %s XOF) — à vérifier', p_provider, p_amount, p_currency, o.total));
    return jsonb_build_object('ok', false, 'reason', 'amount_mismatch');
  end if;
  if o.payment_status = 'paid' then
    return jsonb_build_object('ok', true, 'already_paid', true);
  end if;
  perform set_config('byamashop.internal', 'on', true);
  update public.orders set payment_status = 'paid', paid_at = now(), payment_reference = left(p_provider_ref, 120) where id = o.id;
  perform set_config('byamashop.internal', 'off', true);
  insert into public.order_events (order_id, kind, from_value, to_value, note)
    values (o.id, 'payment', o.payment_status, 'paid', format('Confirmé automatiquement par %s (%s)', p_provider, p_provider_ref));
  return jsonb_build_object('ok', true);
end $$;

revoke execute on function public.confirm_provider_payment(text, int, text, text, text) from public, anon, authenticated;
grant execute on function public.confirm_provider_payment(text, int, text, text, text) to service_role;


-- ===== seed.sql =====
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
