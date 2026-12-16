-- Enable Row Level Security (RLS) on all public tables managed by Prisma.
-- Aura Mart accesses PostgreSQL exclusively from Next.js server routes/components
-- via Prisma (using the privileged `postgres` role). Because Supabase exposes the
-- `public` schema through PostgREST (`anon` and `authenticated` roles), enabling
-- RLS with no permissive policies (and revoking direct grants from those roles)
-- blocks public Data API access while keeping server-side Prisma queries working.

DO $$
DECLARE
  tbl TEXT;
  tables TEXT[] := ARRAY[
    'AdminUser',
    'StoreSettings',
    'Coupon',
    'Product',
    'Order',
    'OrderItem',
    'Review',
    'Banner',
    '_prisma_migrations'
  ];
  has_anon BOOLEAN := EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon');
  has_authenticated BOOLEAN := EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated');
BEGIN
  FOREACH tbl IN ARRAY tables LOOP
    IF to_regclass(format('public.%I', tbl)) IS NOT NULL THEN
      EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', tbl);
      IF has_anon THEN
        EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon', tbl);
      END IF;
      IF has_authenticated THEN
        EXECUTE format('REVOKE ALL ON TABLE public.%I FROM authenticated', tbl);
      END IF;
    END IF;
  END LOOP;
END
$$;
