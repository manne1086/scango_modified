import { createClient } from '@supabase/supabase-js';

// Supabase connection settings come from .env (see .env.example):
//   VITE_SUPABASE_URL=https://<project>.supabase.co
//   VITE_SUPABASE_ANON_KEY=<anon / publishable key>
// Restart the Vite dev server after changing .env.
const SUPABASE_URL: string = import.meta.env.VITE_SUPABASE_URL ?? '';
const SUPABASE_ANON_KEY: string = import.meta.env.VITE_SUPABASE_ANON_KEY ?? '';

const configured = Boolean(SUPABASE_URL && SUPABASE_ANON_KEY);

if (!configured) {
  console.warn('Supabase is not configured (VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY missing in .env). Using offline data where available.');
}

// createClient throws on an empty URL, so use a placeholder when unconfigured.
// Callers should check isSupabaseConfigured() before querying.
export const supabase = createClient(
  configured ? SUPABASE_URL : 'http://localhost:54321',
  configured ? SUPABASE_ANON_KEY : 'not-configured'
);

export const isSupabaseConfigured = () => configured;
