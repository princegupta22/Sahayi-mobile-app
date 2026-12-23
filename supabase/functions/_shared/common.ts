import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

/** The single one-time purchase (Google Play Billing, Android only): ₹149
 *  unlocks the whole app (worker listing, contacts, messages). It is one
 *  "one-time product" in Play Console. Keep productId in sync with
 *  lib/services/payment_service.dart. */
export const PURPOSES = {
  contact: {
    productIds: ["contact_unlock", "worker_listing"], // either Play product works
    amount: 14900, // ₹149 – ledger only; the real price is set in Play Console
  },
} as const;
export type Purpose = keyof typeof PURPOSES;

export const toPurpose = (_v: unknown): Purpose => "contact";

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

export const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

/** Service-role client: bypasses RLS. Only used inside edge functions. */
export const adminClient = () =>
  createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

/** Returns the signed-in user from the request's JWT, or null. */
export async function getUser(req: Request) {
  const auth = req.headers.get("Authorization");
  if (!auth) return null;
  const client = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: auth } } },
  );
  const { data, error } = await client.auth.getUser();
  return error ? null : data.user;
}

/** Turns on everything the purchase unlocks. Idempotent. */
export async function grant(
  admin: ReturnType<typeof adminClient>,
  userId: string,
  _purpose: Purpose,
) {
  const now = new Date().toISOString();
  const { error } = await admin
    .from("profiles")
    .update({
      is_paid: true,
      paid_at: now,
      is_worker_paid: true,
      worker_paid_at: now,
    })
    .eq("id", userId);
  if (error) throw error;
}
