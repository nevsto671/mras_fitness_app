import { redirect } from '@sveltejs/kit'
import { createClient } from '@supabase/supabase-js'
import Stripe from 'stripe'
import {
  STRIPE_SECRET_KEY,
  STRIPE_BASE_PRICE_ID,
  STRIPE_SEAT_PRICE_ID,
  SUPABASE_SERVICE_ROLE_KEY,
} from '$env/static/private'
import { PUBLIC_SUPABASE_URL } from '$env/static/public'
import type { Database } from '$lib/types/database'
import type { RequestHandler } from './$types'

const stripe = new Stripe(STRIPE_SECRET_KEY)

export const GET: RequestHandler = async ({ url, locals: { supabase } }) => {
  const code = url.searchParams.get('code')
  if (!code) throw redirect(303, '/auth/login?error=missing_code')

  const { data, error } = await supabase.auth.exchangeCodeForSession(code)
  if (error || !data.session) throw redirect(303, '/auth/login?error=callback_failed')

  const userId = data.session.user.id
  const email = data.session.user.email!
  const name = (data.session.user.user_metadata?.name as string | undefined) ?? email
  const role = (data.session.user.user_metadata?.role as string | undefined) ?? 'client'

  if (role === 'client') throw redirect(303, '/auth/login?error=client_account')

  // Use service-role client for DB writes — bypasses RLS for first-login setup
  const admin = createClient<Database>(PUBLIC_SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

  // Check if trainer profile already exists (returning user)
  const { data: existing } = await admin
    .from('trainer_profiles')
    .select('id')
    .eq('user_id', userId)
    .single()

  if (existing) throw redirect(303, '/clients')

  // First login — create Stripe customer + 14-day trial subscription
  const customer = await stripe.customers.create({
    email,
    name,
    metadata: { supabase_user_id: userId },
  })

  const subscription = await stripe.subscriptions.create({
    customer: customer.id,
    items: [
      { price: STRIPE_BASE_PRICE_ID, quantity: 1 },
      { price: STRIPE_SEAT_PRICE_ID, quantity: 1 },
    ],
    trial_period_days: 14,
    payment_behavior: 'default_incomplete',
    payment_settings: { save_default_payment_method: 'on_subscription' },
  })

  // Persist trainer profile + subscription (admin client bypasses RLS)
  await admin.from('users')
    .update({ stripe_customer_id: customer.id })
    .eq('id', userId)

  await admin.from('trainer_profiles').insert({ user_id: userId })

  await admin.from('subscriptions').insert({
    trainer_id: userId,
    stripe_subscription_id: subscription.id,
    stripe_customer_id: customer.id,
    status: subscription.status,
    seat_count: 1,
    trial_end: new Date((subscription.trial_end ?? 0) * 1000).toISOString(),
    current_period_end: new Date(subscription.current_period_end * 1000).toISOString(),
  })

  throw redirect(303, '/clients')
}
