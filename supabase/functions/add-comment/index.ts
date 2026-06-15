import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";
import { getProfile } from "../_shared/auth.ts";

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		const { ticketId, userId, userName, content, callerId } = await req.json();

		// Validate input
		if (!ticketId || !userId || !content || !callerId) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Missing required fields: ticketId, userId, content, callerId",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		if (content.trim().length === 0) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Comment content cannot be empty",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		if (content.length > 5000) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Comment content must not exceed 5000 characters",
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

		// Verify callerId matches the userId they claim to be
		if (callerId !== userId) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Caller ID does not match user ID",
				}),
				{
					status: 403,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();
		const now = new Date().toISOString();

		// Verify ticket exists
		const { data: ticket, error: ticketError } = await admin
			.from("tickets")
			.select("id, title, status, created_by, assigned_to")
			.eq("id", ticketId)
			.single();

		if (ticketError || !ticket) {
			return new Response(
				JSON.stringify({ success: false, error: "Ticket not found" }),
				{
					status: 404,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Cannot comment on closed tickets
		if (ticket.status === "closed") {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Cannot add comments to a closed ticket",
				}),
				{
					status: 409,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Insert comment
		const { error: commentError } = await admin.from("comments").insert({
			ticket_id: ticketId,
			user_id: userId,
			user_name: userName || profile.full_name,
			content: content.trim(),
			created_at: now,
		});

		if (commentError) throw commentError;

		// Touch ticket updated_at
		const { error: touchError } = await admin
			.from("tickets")
			.update({ updated_at: now })
			.eq("id", ticketId);

		if (touchError) console.error("Failed to touch ticket:", touchError);

		// Log activity
		const { error: activityError } = await admin
			.from("ticket_activities")
			.insert({
				ticket_id: ticketId,
				activity_type: "commented",
				performed_by: userId,
				performed_by_name: userName || profile.full_name,
				description: "Menambahkan komentar",
				created_at: now,
			});

		if (activityError) console.error("Failed to log activity:", activityError);

		// Notify ticket creator and assigned helpdesk (excluding the commenter)
		const recipients: string[] = [];
		if (ticket.created_by && ticket.created_by !== userId) {
			recipients.push(ticket.created_by);
		}
		if (
			ticket.assigned_to &&
			ticket.assigned_to !== userId &&
			!recipients.includes(ticket.assigned_to)
		) {
			recipients.push(ticket.assigned_to);
		}

		if (recipients.length > 0) {
			const notifications = recipients.map((recipientId) => ({
				user_id: recipientId,
				title: "Komentar Baru",
				message: `${profile.full_name} menambahkan komentar pada tiket "${ticket.title}".`,
				notification_type: "commentAdded",
				ticket_id: ticketId,
				is_read: false,
			}));

			const { error: notifError } = await admin
				.from("notifications")
				.insert(notifications);

			if (notifError)
				console.error("Failed to create notifications:", notifError);
		}

		// Fetch updated ticket with relations
		const { data: updatedTicket } = await admin
			.from("tickets")
			.select(
				"*, comments:comments(*), attachments:attachments(*), history:ticket_activities(*)",
			)
			.eq("id", ticketId)
			.single();

		return new Response(
			JSON.stringify({ success: true, data: updatedTicket }),
			{
				status: 200,
				headers: { ...corsHeaders, "Content-Type": "application/json" },
			},
		);
	} catch (err) {
		console.error("add-comment error:", err);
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
