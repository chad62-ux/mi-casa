-- MI CASA — Brouillon de schéma Supabase (Lot B, à valider avant application)
-- ============================================================================
-- Document de préparation UNIQUEMENT : ne pas appliquer tel quel sans revue.
-- Conventions : PostgreSQL 15+, RLS activée partout, montants en FCFA entiers,
-- horodatages timestamptz (UTC), suppression des biens = archivage (status),
-- jamais de DELETE physique sur les annonces (traçabilité modération).
--
-- Buckets Storage prévus (à créer dans le tableau de bord / via migration) :
--   - property-images : lecture publique, écriture propriétaire authentifié
--   - kyc-documents   : privé (agences membres + admins uniquement)

create extension if not exists pg_trgm;

-- ----------------------------------------------------------------------------
-- Profils (1 ligne par utilisateur auth.users)
-- ----------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  phone text unique,
  email text unique,
  full_name text not null default '',
  city text,
  avatar_path text,
  role text not null default 'user'
    check (role in ('user', 'agency_admin', 'admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- Agences et membres
-- ----------------------------------------------------------------------------
create table public.agencies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  legal_name text,
  rccm_number text,
  nif_number text,
  city text not null,
  description text not null default '',
  phone text,
  email text,
  verification_status text not null default 'pending'
    check (verification_status in ('pending', 'verified', 'rejected', 'suspended')),
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.agency_members (
  agency_id uuid not null references public.agencies (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'agent' check (role in ('admin', 'agent')),
  status text not null default 'invited'
    check (status in ('invited', 'active')),
  invited_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  primary key (agency_id, user_id)
);

-- ----------------------------------------------------------------------------
-- Biens (annonces) et images
-- ----------------------------------------------------------------------------
create table public.properties (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  agency_id uuid references public.agencies (id) on delete set null,
  title text not null,
  description text not null default '',
  kind text not null check (kind in ('apartment', 'house', 'duplex', 'office', 'land')),
  transaction text not null check (transaction in ('rent', 'sale')),
  price_fcfa bigint not null check (price_fcfa >= 0),
  city text not null,
  neighborhood text not null,
  address text,
  bedrooms int check (bedrooms >= 0),
  bathrooms int check (bathrooms >= 0),
  area_m2 int check (area_m2 > 0),
  furnished boolean not null default false,
  status text not null default 'draft'
    check (status in ('draft', 'pending_moderation', 'published', 'rejected', 'rented', 'archived')),
  boost_until timestamptz,
  views_count int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index properties_public_idx
  on public.properties (created_at desc) where status = 'published';
create index properties_city_idx
  on public.properties (city, neighborhood) where status = 'published';
create index properties_title_trgm_idx
  on public.properties using gin (title gin_trgm_ops);

create table public.property_images (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  storage_path text not null,
  position int not null default 0,
  created_at timestamptz not null default now()
);

create table public.favorites (
  user_id uuid not null references public.profiles (id) on delete cascade,
  property_id uuid not null references public.properties (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, property_id)
);

-- ----------------------------------------------------------------------------
-- Messagerie
-- ----------------------------------------------------------------------------
create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  property_id uuid references public.properties (id) on delete set null,
  buyer_id uuid not null references public.profiles (id) on delete cascade,
  seller_id uuid not null references public.profiles (id) on delete cascade,
  last_message_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (property_id, buyer_id, seller_id)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  sender_id uuid not null references public.profiles (id) on delete cascade,
  body text not null default '',
  attachment_path text,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index messages_conversation_idx
  on public.messages (conversation_id, created_at);

create table public.blocked_users (
  blocker_id uuid not null references public.profiles (id) on delete cascade,
  blocked_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id)
);

-- ----------------------------------------------------------------------------
-- Signalements (modération)
-- ----------------------------------------------------------------------------
create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles (id) on delete cascade,
  property_id uuid references public.properties (id) on delete set null,
  message_id uuid references public.messages (id) on delete set null,
  reason text not null,
  status text not null default 'open'
    check (status in ('open', 'resolved', 'dismissed')),
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- Paiements Mobile Money et abonnements agences
-- ----------------------------------------------------------------------------
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  agency_id uuid references public.agencies (id) on delete set null,
  property_id uuid references public.properties (id) on delete set null,
  kind text not null check (kind in ('boost', 'subscription')),
  plan_days int,
  amount_fcfa bigint not null check (amount_fcfa >= 0),
  operator text not null check (operator in ('airtel', 'moov')),
  phone text not null,
  reference text not null unique,
  status text not null default 'initiated'
    check (status in ('initiated', 'pending', 'confirmed', 'failed', 'cancelled')),
  created_at timestamptz not null default now(),
  confirmed_at timestamptz
);

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  agency_id uuid not null references public.agencies (id) on delete cascade,
  plan text not null check (plan in ('essential', 'pro')),
  amount_fcfa bigint not null check (amount_fcfa >= 0),
  status text not null default 'active'
    check (status in ('active', 'past_due', 'cancelled', 'expired')),
  current_period_start timestamptz not null default now(),
  current_period_end timestamptz not null,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- Recherches enregistrées, notifications, jetons FCM
-- ----------------------------------------------------------------------------
create table public.saved_searches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  criteria jsonb not null default '{}'::jsonb,
  frequency text not null default 'daily'
    check (frequency in ('instant', 'daily', 'weekly')),
  created_at timestamptz not null default now()
);

create table public.device_tokens (
  user_id uuid not null references public.profiles (id) on delete cascade,
  token text not null unique,
  platform text not null default 'android',
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  body text not null default '',
  data jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- Row Level Security : principes (policies détaillées à la migration)
-- ----------------------------------------------------------------------------
-- alter table ... enable row level security sur toutes les tables.
--   profiles        : lecture publique des champs publics, écriture soi-même
--   properties      : lecture publique si status = 'published',
--                     CRUD propriétaire (ou membre agence actif), admin tout
--   property_images : aligné sur properties + bucket public en lecture
--   favorites       : soi-même uniquement
--   conversations   : participants uniquement (buyer ou seller)
--   messages        : participants de la conversation ; envoi = sender_id = auth.uid()
--   blocked_users   : soi-même (blocker_id = auth.uid())
--   reports         : création par tout utilisateur connecté,
--                     lecture/mise à jour admin uniquement
--   payments        : lecture par le payeur et les admins d'agence ;
--                     écriture réservée à la fonction serveur Mobile Money
--                     (service_role), jamais depuis le client
--   subscriptions   : lecture par les admins de l'agence
--   saved_searches / device_tokens / notifications : soi-même uniquement
--   agencies        : lecture publique si verified ; membres actifs lisent tout
--   agency_members  : admins de l'agence gèrent, l'intéressé voit sa ligne
