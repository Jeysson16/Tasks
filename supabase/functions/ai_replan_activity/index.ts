import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  const { activity, context, suggestion } = await req.json();
  const url = Deno.env.get("SUPABASE_URL")!;
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const supabase = createClient(url, key);
  await supabase.from("notifications").insert({
    user_id: activity.user_id,
    activity_id: activity.id,
    type: "suggestion",
    title: `Sugerencia de reprogramación`,
    body: suggestion.reason ?? "IA propone una nueva ventana",
    scheduled_at: new Date().toISOString(),
    source: "ai",
    priority: activity.priority,
    action_required: true,
    metadata: { suggestion, context },
  });
  return new Response(JSON.stringify({ ok: true }), { headers: { "Content-Type": "application/json" } });
});

