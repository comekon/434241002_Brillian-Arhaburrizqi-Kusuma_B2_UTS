import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";
import { requireRole } from "../_shared/auth.ts";

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		const { ticketId, status, callerId } = await req.json();

		// Validate input
		if (!ticketId || !status || !callerId) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Missing required fields: ticketId, status, callerId",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const validStatuses = ["open", "inProgress", "resolved", "closed"];
		if (!validStatuses.includes(status)) {
			return new Response(
				JSON.stringify({
					success: false,
					error: `Invalid status. Must be one of: ${validStatuses.join(", ")}`,
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Only admin and helpdesk can change status
		const profile = await requireRole(callerId, ["admin", "helpdesk"]);
		if (!profile) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Forbidden: only admin or helpdesk can change ticket status",
				}),
				{
					status: 403,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();
		const now = new Date().toISOString();

		// Fetch current ticket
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

		// Helpdesk can only modify tickets assigned to them
		if (profile.role === "helpdesk" && ticket.assigned_to !== callerId) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Forbidden: you can only modify tickets assigned to you",
				}),
				{
					status: 403,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Idempotency check
		if (ticket.status === status) {
			return new Response(
				JSON.stringify({
					success: false,
					error: `Ticket is already "${status}"`,
				}),
				{
					status: 409,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const fromStatus = ticket.status;

		// Update ticket
		const updatePayload: Record<string, unknown> = {
			status,
			updated_at: now,
		};
		if (status === "resolved") {
			updatePayload.resolved_at = now;
		}

		const { error: updateError } = await admin
			.from("tickets")
			.update(updatePayload)
			.eq("id", ticketId);

		if (updateError) throw updateError;

		// Log activity
		const activityType = status === "closed" ? "closed" : "statusChanged";
		const { error: activityError } = await admin
			.from("ticket_activities")
			.insert({
				ticket_id: ticketId,
				activity_type: activityType,
				performed_by: callerId,
				performed_by_name: profile.full_name,
				description: `Status berubah dari ${fromStatus} ke ${status}`,
				from_status: fromStatus,
				to_status: status,
				created_at: now,
			});

		if (activityError) console.error("Failed to log activity:", activityError);

		// Build notification recipients (creator + assigned helpdesk, excluding the caller)
		const recipients: string[] = [];
		if (ticket.created_by && ticket.created_by !== callerId) {
			recipients.push(ticket.created_by);
		}
		if (
			ticket.assigned_to &&
			ticket.assigned_to !== callerId &&
			!recipients.includes(ticket.assigned_to)
		) {
			recipients.push(ticket.assigned_to);
		}

		if (recipients.length > 0) {
			const notifications = recipients.map((userId) => ({
				user_id: userId,
				title: "Status Tiket Diubah",
				message: `Tiket "${ticket.title}" statusnya berubah menjadi ${status}.`,
				notification_type: "ticketUpdated",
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
		console.error("escalate-ticket error:", err);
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
