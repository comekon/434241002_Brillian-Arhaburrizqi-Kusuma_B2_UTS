import { hashSync } from "https://deno.land/x/bcrypt@v0.4.1/mod.ts";
import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";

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

		const { username, email, password, fullName } = await req.json();

		// Validate input
		if (!username || !email || !password || !fullName) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Missing required fields: username, email, password, fullName",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		if (typeof username !== "string" || username.trim().length < 3) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Username must be at least 3 characters",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		if (typeof password !== "string" || password.length < 6) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Password must be at least 6 characters",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();

		// Check username uniqueness
		const { data: existingByUsername } = await admin
			.from("profiles")
			.select("id")
			.eq("username", username.trim())
			.maybeSingle();

		if (existingByUsername) {
			return new Response(
				JSON.stringify({ success: false, error: "Username already exists" }),
				{
					status: 409,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Check email uniqueness
		const { data: existingByEmail } = await admin
			.from("profiles")
			.select("id")
			.eq("email", email.trim())
			.maybeSingle();

		if (existingByEmail) {
			return new Response(
				JSON.stringify({ success: false, error: "Email already exists" }),
				{
					status: 409,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Hash password server-side (bcrypt) — plaintext never persisted
		const passwordHash = hashSync(password, 10);

		// Insert new profile
		const { data: profile, error: insertError } = await admin
			.from("profiles")
			.insert({
				username: username.trim(),
				email: email.trim(),
				password_hash: passwordHash,
				full_name: fullName.trim(),
				role: "user",
			})
			.select()
			.single();

		if (insertError) throw insertError;

		// Strip password_hash before returning
		const { password_hash: _omitted, ...safeProfile } = profile;

		return new Response(JSON.stringify({ success: true, data: safeProfile }), {
			status: 201,
			headers: { ...corsHeaders, "Content-Type": "application/json" },
		});
	} catch (err) {
		console.error("register error:", err);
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
