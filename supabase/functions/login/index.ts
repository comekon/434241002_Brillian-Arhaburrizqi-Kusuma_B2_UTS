import { compareSync } from "https://deno.land/x/bcrypt@v0.4.1/mod.ts";
import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";

async function makeJwtAsync(
	payload: Record<string, unknown>,
	secret: string,
): Promise<string> {
	const encoder = new TextEncoder();

	function base64url(data: Uint8Array): string {
		let binary = "";
		for (const byte of data) binary += String.fromCharCode(byte);
		return btoa(binary)
			.replace(/\+/g, "-")
			.replace(/\//g, "_")
			.replace(/=+$/, "");
	}

	const header = { alg: "HS256", typ: "JWT" };
	const headerB64 = base64url(encoder.encode(JSON.stringify(header)));
	const payloadB64 = base64url(encoder.encode(JSON.stringify(payload)));
	const signInput = `${headerB64}.${payloadB64}`;

	const key = await crypto.subtle.importKey(
		"raw",
		encoder.encode(secret),
		{ name: "HMAC", hash: "SHA-256" },
		false,
		["sign"],
	);

	const signature = await crypto.subtle.sign(
		"HMAC",
		key,
		encoder.encode(signInput),
	);
	const signatureB64 = base64url(new Uint8Array(signature));

	return `${signInput}.${signatureB64}`;
}

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		if (req.method !== "POST") {
			return new Response(
				JSON.stringify({ success: false, error: "Method not allowed" }),
				{
					status: 405,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const body = await req.json();
		const { username, password } = body;

		if (!username || !password) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Missing required fields: username, password",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Look up user by username (fetch full profile for response,
		// plus password_hash for verification)
		const admin = createAdminClient();
		const { data: users, error: fetchError } = await admin
			.from("profiles")
			.select("*")
			.eq("username", username)
			.limit(1);

		if (fetchError) throw fetchError;

		if (!users || users.length === 0) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Invalid username or password",
				}),
				{
					status: 401,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const user = users[0];

		// Verify password using bcrypt
		const passwordValid = compareSync(password, user.password_hash);
		if (!passwordValid) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Invalid username or password",
				}),
				{
					status: 401,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Generate JWT
		const jwtSecret = Deno.env.get("JWT_SECRET");
		if (!jwtSecret) {
			console.error("JWT_SECRET env var is not set");
			return new Response(
				JSON.stringify({ success: false, error: "Server configuration error" }),
				{
					status: 500,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const issuedAt = Math.floor(Date.now() / 1000);
		const expiresAt = issuedAt + 60 * 60 * 24; // 24 hours

		const token = await makeJwtAsync(
			{
				sub: user.id,
				username: user.username,
				role: user.role,
				iat: issuedAt,
				exp: expiresAt,
			},
			jwtSecret,
		);

		// Strip password_hash before returning the profile to the client.
		const { password_hash: _omitted, ...safeProfile } = user;

		return new Response(
			JSON.stringify({
				success: true,
				token,
				data: safeProfile,
			}),
			{
				status: 200,
				headers: { ...corsHeaders, "Content-Type": "application/json" },
			},
		);
	} catch (err) {
		console.error("login error:", err);
		return new Response(
			JSON.stringify({
				success: false,
				error: err.message || "Internal server error",
			}),
			{
				status: 500,
				headers: { ...corsHeaders, "Content-Type": "application/json" },
			},
		);
	}
});
