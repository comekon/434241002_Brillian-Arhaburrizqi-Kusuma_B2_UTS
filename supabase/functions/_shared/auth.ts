import { createAnonClient } from "./supabase-client.ts";

interface Profile {
	id: string;
	username: string;
	email: string;
	full_name: string;
	role: string;
	avatar_url: string | null;
	created_at: string;
}

/**
 * Look up a user's profile and validate that they exist.
 * Returns null if user not found.
 */
export async function getProfile(userId: string): Promise<Profile | null> {
	const client = createAnonClient();
	const { data, error } = await client
		.from("profiles")
		.select("*")
		.eq("id", userId)
		.single();

	if (error || !data) return null;
	return data as Profile;
}

/**
 * Validate that a user has one of the allowed roles.
 * Returns the profile if authorized, null otherwise.
 */
export async function requireRole(
	userId: string,
	allowedRoles: string[],
): Promise<Profile | null> {
	const profile = await getProfile(userId);
	if (!profile) return null;
	if (!allowedRoles.includes(profile.role)) return null;
	return profile;
}

/**
 * Get all admin user IDs (for notifications).
 */
export async function getAdminUserIds(): Promise<string[]> {
	const client = createAnonClient();
	const { data } = await client
		.from("profiles")
		.select("id")
		.eq("role", "admin");

	return (data ?? []).map((p: { id: string }) => p.id);
}
