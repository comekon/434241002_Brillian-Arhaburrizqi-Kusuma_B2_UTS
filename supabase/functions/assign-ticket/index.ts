import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";
import { requireRole } from "../_shared/auth.ts";

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		const { ticketId, helpdeskId, callerId } = await req.json();

		// Validate input
		if (!ticketId || !helpdeskId || !callerId) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Missing required fields: ticketId, helpdeskId, callerId",
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Only admins can assign tickets
		const profile = await requireRole(callerId, ["admin"]);
		if (!profile) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Forbidden: only admins can assign tickets",
				}),
				{
					status: 403,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();
		const now = new Date().toISOString();

		// Verify ticket exists and is not yet assigned
		const { data: ticket, error: ticketError } = await admin
			.from("tickets")
			.select("id, title, assigned_to, created_by")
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

		if (ticket.assigned_to) {
			return new Response(
				JSON.stringify({ success: false, error: "Ticket is already assigned" }),
				{
					status: 409,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Verify helpdesk user exists and has correct role
		const { data: helpdesk, error: helpdeskError } = await admin
			.from("profiles")
			.select("id, full_name, role")
			.eq("id", helpdeskId)
			.single();

		if (
			helpdeskError ||
			!helpdesk ||
			!["helpdesk", "admin"].includes(helpdesk.role)
		) {
			return new Response(
				JSON.stringify({ success: false, error: "Invalid helpdesk user" }),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Update ticket
		const { error: updateError } = await admin
			.from("tickets")
			.update({
				assigned_to: helpdeskId,
				status: "inProgress",
				updated_at: now,
			})
			.eq("id", ticketId);

		if (updateError) throw updateError;

		// Log activity
		const { error: activityError } = await admin
			.from("ticket_activities")
			.insert({
				ticket_id: ticketId,
				activity_type: "assigned",
				performed_by: callerId,
				performed_by_name: profile.full_name,
				description: `Ditugaskan kepada ${helpdesk.full_name}`,
				assigned_to_name: helpdesk.full_name,
				created_at: now,
			});

		if (activityError) console.error("Failed to log activity:", activityError);

		// Notify the assigned helpdesk
		const { error: notifError } = await admin.from("notifications").insert({
			user_id: helpdeskId,
			title: "Tiket Ditugaskan",
			message: `Admin menugaskan tiket "${ticket.title}" kepada Anda.`,
			notification_type: "ticketAssigned",
			ticket_id: ticketId,
			is_read: false,
		});

		if (notifError) console.error("Failed to create notification:", notifError);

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
		console.error("assign-ticket error:", err);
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
