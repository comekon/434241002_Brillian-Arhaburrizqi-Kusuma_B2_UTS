import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";
import { getProfile } from "../_shared/auth.ts";

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		const { callerId } = await req.json();

		if (!callerId) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Missing required field: callerId",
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

		// Build query based on role
		let query = admin.from("tickets").select("status, priority");
		if (profile.role === "user") {
			query = query.eq("created_by", callerId);
		} else if (profile.role === "helpdesk") {
			query = query.eq("assigned_to", callerId);
		}
		// admin sees everything (no filter)

		const { data: tickets, error } = await query;

		if (error) throw error;

		// Aggregate by status
		const statusCounts: Record<string, number> = {
			open: 0,
			inProgress: 0,
			resolved: 0,
			closed: 0,
			total: 0,
		};

		// Aggregate by priority
		const priorityCounts: Record<string, number> = {
			low: 0,
			medium: 0,
			high: 0,
			urgent: 0,
		};

		for (const ticket of tickets ?? []) {
			const s = ticket.status as string;
			const p = ticket.priority as string;
			if (s in statusCounts) statusCounts[s]++;
			if (p in priorityCounts) priorityCounts[p]++;
			statusCounts.total++;
		}

		return new Response(
			JSON.stringify({
				success: true,
				data: {
					role: profile.role,
					byStatus: statusCounts,
					byPriority: priorityCounts,
				},
			}),
			{
				status: 200,
				headers: { ...corsHeaders, "Content-Type": "application/json" },
			},
		);
	} catch (err) {
		console.error("get-dashboard-stats error:", err);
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
