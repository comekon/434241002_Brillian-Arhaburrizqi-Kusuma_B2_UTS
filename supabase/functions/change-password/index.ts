import {
	compareSync,
	hashSync,
} from "https://deno.land/x/bcrypt@v0.4.1/mod.ts";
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

		const { userId, currentPassword, newPassword } = await req.json();

		// Validate input
		if (!userId || !currentPassword || !newPassword) {
			return new Response(
				JSON.stringify({
					success: false,
					error:
						"Missing required fields: userId, currentPassword, newPassword",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		if (typeof newPassword !== "string" || newPassword.length < 6) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "New password must be at least 6 characters",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();

		// Fetch current password hash server-side
		const { data: user, error: fetchError } = await admin
			.from("profiles")
			.select("id, password_hash")
			.eq("id", userId)
			.single();

		if (fetchError || !user) {
			return new Response(
				JSON.stringify({ success: false, error: "User not found" }),
				{
					status: 404,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Verify current password server-side
		const passwordValid = compareSync(currentPassword, user.password_hash);
		if (!passwordValid) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Current password is incorrect",
				}),
				{
					status: 401,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Hash new password server-side and persist
		const newHash = hashSync(newPassword, 10);
		const { error: updateError } = await admin
			.from("profiles")
			.update({ password_hash: newHash })
			.eq("id", userId);

		if (updateError) throw updateError;

		return new Response(JSON.stringify({ success: true }), {
			status: 200,
			headers: { ...corsHeaders, "Content-Type": "application/json" },
		});
	} catch (err) {
		console.error("change-password error:", err);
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
