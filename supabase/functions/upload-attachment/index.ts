import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { createAdminClient } from "../_shared/supabase-client.ts";
import { getProfile } from "../_shared/auth.ts";

const MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024; // 5 MB
const ALLOWED_MIME_TYPES = [
	"image/jpeg",
	"image/png",
	"image/gif",
	"image/webp",
	"application/pdf",
];

Deno.serve(async (req) => {
	const corsResponse = handleCors(req);
	if (corsResponse) return corsResponse;

	try {
		const { ticketId, callerId, fileName, fileDataBase64, contentType } =
			await req.json();

		// Validate input
		if (!ticketId || !callerId || !fileName || !fileDataBase64) {
			return new Response(
				JSON.stringify({
					success: false,
					error:
						"Missing required fields: ticketId, callerId, fileName, fileDataBase64",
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

		// Validate MIME type
		const mime = contentType || "application/octet-stream";
		if (!ALLOWED_MIME_TYPES.includes(mime)) {
			return new Response(
				JSON.stringify({
					success: false,
					error: `File type "${mime}" not allowed. Allowed: ${ALLOWED_MIME_TYPES.join(", ")}`,
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Decode base64 and check size
		const fileBytes = Uint8Array.from(atob(fileDataBase64), (c) =>
			c.charCodeAt(0),
		);
		if (fileBytes.length > MAX_FILE_SIZE_BYTES) {
			return new Response(
				JSON.stringify({
					success: false,
					error: `File too large. Maximum size is ${MAX_FILE_SIZE_BYTES / 1024 / 1024}MB`,
				}),
				{
					status: 400,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		const admin = createAdminClient();

		// Verify ticket exists
		const { data: ticket, error: ticketError } = await admin
			.from("tickets")
			.select("id, created_by, assigned_to")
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

		// Only ticket creator, assigned helpdesk, or admin can upload attachments
		const isAdmin = profile.role === "admin";
		const isCreator = ticket.created_by === callerId;
		const isAssigned = ticket.assigned_to === callerId;
		if (!isAdmin && !isCreator && !isAssigned) {
			return new Response(
				JSON.stringify({
					success: false,
					error: "Forbidden: you cannot upload attachments to this ticket",
				}),
				{
					status: 403,
					headers: { ...corsHeaders, "Content-Type": "application/json" },
				},
			);
		}

		// Generate safe storage path
		const ext = fileName.split(".").pop() || "bin";
		const uuid = crypto.randomUUID();
		const storagePath = `${ticketId}/${uuid}.${ext}`;

		// Upload to Supabase Storage
		const { error: uploadError } = await admin.storage
			.from("attachments")
			.upload(storagePath, fileBytes, {
				contentType: mime,
				upsert: false,
			});

		if (uploadError) throw uploadError;

		// Get the public URL
		const { data: urlData } = admin.storage
			.from("attachments")
			.getPublicUrl(storagePath);

		const publicUrl = urlData.publicUrl;

		// Insert attachment record
		const { data: attachment, error: insertError } = await admin
			.from("attachments")
			.insert({
				ticket_id: ticketId,
				file_url: publicUrl,
				file_name: fileName,
			})
			.select()
			.single();

		if (insertError) throw insertError;

		return new Response(
			JSON.stringify({ success: true, data: { attachment, storagePath } }),
			{
				status: 201,
				headers: { ...corsHeaders, "Content-Type": "application/json" },
			},
		);
	} catch (err) {
		console.error("upload-attachment error:", err);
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
