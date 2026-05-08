import Stripe from 'https://esm.sh/stripe@14'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY')!)
const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
)

const SEAT_PRICE_ID = Deno.env.get('STRIPE_SEAT_PRICE_ID')!

Deno.serve(async (req) => {
  const { trainer_id, client_id } = await req.json()

  // 1. Create assignment
  const { error: assignError } = await supabase
    .from('trainer_client_assignments')
    .insert({ trainer_id, client_id, status: 'active' })

  if (assignError) {
    return new Response(JSON.stringify({ error: assignError.message }), { status: 400 })
  }

  // 2. Increment Stripe seat
  const { data: sub } = await supabase
    .from('subscriptions')
    .select('stripe_subscription_id, seat_count')
    .eq('trainer_id', trainer_id)
    .single()

  if (sub?.stripe_subscription_id) {
    const stripeSub = await stripe.subscriptions.retrieve(sub.stripe_subscription_id)
    const seatItem = stripeSub.items.data.find(i => i.price.id === SEAT_PRICE_ID)

    if (seatItem) {
      await stripe.subscriptionItems.update(seatItem.id, {
        quantity: (seatItem.quantity ?? 1) + 1,
        proration_behavior: 'always_invoice',
      })
    }

    await supabase.from('subscriptions')
      .update({ seat_count: (sub.seat_count ?? 1) + 1 })
      .eq('trainer_id', trainer_id)
  }

  return new Response(JSON.stringify({ ok: true }), { status: 200 })
})
