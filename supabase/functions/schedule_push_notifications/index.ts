import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  const { activity_id, user_id, title, start_at, priority } = await req.json();
  const url = Deno.env.get("SUPABASE_URL")!;
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const supabase = createClient(url, key);
  const offsets = priority === 1 ? [30, 10, 5] : priority === 2 ? [15, 5] : [10];
  for (const minutes of offsets) {
    const when = new Date(new Date(start_at).getTime() - minutes * 60000).toISOString();
    await supabase.from("notifications").insert({
      user_id,
      activity_id,
      type: "reminder",
      title,
      body: `Empieza en ${minutes} minutos`,
      scheduled_at: when,
      source: "system",
      priority,
      action_required: false,
    });
  }
  await supabase.from("notifications").insert({
    user_id,
    activity_id,
    type: "reminder",
    title,
    body: "Inicio de actividad",
    scheduled_at: start_at,
    source: "system",
    priority,
    action_required: false,
  });
  return new Response(JSON.stringify({ ok: true }), { headers: { "Content-Type": "application/json" } });
});

