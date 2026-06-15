import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";
import { getProfile, getAdminUserIds } from "../_shared/auth.ts";

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		const { callerId, title, description, category, priority } =
			await req.json();

		// Validate input
		if (!callerId || !title || !description || !category || !priority) {
			return new Response(
				JSON.stringify({
					success: false,
					error:
						"Missing required fields: callerId, title, description, category, priority",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const validPriorities = ["low", "medium", "high", "urgent"];
		const validCategories = [
			"General",
			"Hardware",
			"Software",
			"Network",
			"Account",
			"Other",
		];
		if (!validPriorities.includes(priority)) {
			return new Response(
				JSON.stringify({
					success: false,
					error: `Invalid priority. Must be one of: ${validPriorities.join(", ")}`,
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}
		if (!validCategories.includes(category)) {
			return new Response(
				JSON.stringify({
					success: false,
					error: `Invalid category. Must be one of: ${validCategories.join(", ")}`,
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}
		if (title.length < 5 || title.length > 200) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Title must be between 5 and 200 characters",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}
		if (description.length < 20) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Description must be at least 20 characters",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Validate caller exists
		const profile = await getProfile(callerId);
		if (!profile) {
			return new Response(
				JSON.stringify({ success: false, error: "Caller not found" }),
				{
					status: 401,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();
		const now = new Date().toISOString();

		// Create ticket
		const { data: ticket, error: insertError } = await admin
			.from("tickets")
			.insert({
				title: title.trim(),
				description: description.trim(),
				category,
				status: "open",
				priority,
				created_by: callerId,
				created_at: now,
			})
			.select()
			.single();

		if (insertError) throw insertError;

		const ticketId = ticket.id;

		// Log activity
		const { error: activityError } = await admin
			.from("ticket_activities")
			.insert({
				ticket_id: ticketId,
				activity_type: "created",
				performed_by: callerId,
				performed_by_name: profile.full_name,
				description: "Tiket dibuat",
				created_at: now,
			});

		if (activityError) console.error("Failed to log activity:", activityError);

		// Notify all admins
		const adminIds = await getAdminUserIds();
		if (adminIds.length > 0) {
			const notifications = adminIds.map((adminId) => ({
				user_id: adminId,
				title: "Tiket Baru",
				message: `${profile.full_name} membuat tiket "${title.trim()}".`,
				notification_type: "ticketCreated",
				ticket_id: ticketId,
				is_read: false,
			}));

			const { error: notifError } = await admin
				.from("notifications")
				.insert(notifications);

			if (notifError)
				console.error("Failed to create admin notifications:", notifError);
		}

		// Fetch full ticket with relations
		const { data: fullTicket } = await admin
			.from("tickets")
			.select(
				"*, comments:comments(*), attachments:attachments(*), history:ticket_activities(*)",
			)
			.eq("id", ticketId)
			.single();

		return new Response(JSON.stringify({ success: true, data: fullTicket }), {
			status: 201,
			headers: { ...corsHeaders, "Content-Type": "application/json" },
		});
	} catch (err) {
		console.error("create-ticket error:", err);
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
