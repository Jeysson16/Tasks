import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  const { user_id, summary } = await req.json();
  const url = Deno.env.get("SUPABASE_URL")!;
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const supabase = createClient(url, key);
  await supabase.from("notifications").insert({
    user_id,
    type: "summary",
    title: "Resumen diario",
    body: summary,
    scheduled_at: new Date().toISOString(),
    source: "ai",
    priority: 2,
    action_required: false,
  });
  return new Response(JSON.stringify({ ok: true }), { headers: { "Content-Type": "application/json" } });
});

