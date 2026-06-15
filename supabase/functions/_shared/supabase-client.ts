import { createClient, type SupabaseClient } from "jsr:@supabase/supabase-js@2";

/**
 * Create a client using the anon key.
 * Used for read operations and role checks (subject to RLS).
 */
export function createAnonClient(): SupabaseClient {
	return createClient(
		Deno.env.get("SUPABASE_URL") ?? "",
		Deno.env.get("SUPABASE_ANON_KEY") ?? "",
	);
}

/**
 * Create a client using the service_role key.
 * Bypasses RLS — use only for validated write operations inside Edge Functions.
 */
export function createAdminClient(): SupabaseClient {
	return createClient(
		Deno.env.get("SUPABASE_URL") ?? "",
		Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
	);
}
