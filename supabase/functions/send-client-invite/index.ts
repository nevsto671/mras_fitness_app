import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders })
  }

  const authHeader = req.headers.get('Authorization')
  if (!authHeader) {
    return new Response(JSON.stringify({ error: 'Missing authorization header' }), {
      status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: authHeader } } }
  )

  const { data: { user }, error: authError } = await supabase.auth.getUser()
  if (authError || !user) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  const { data: userRow } = await supabase
    .from('users')
    .select('role')
    .eq('id', user.id)
    .single()

  if ((userRow as { role: string } | null)?.role !== 'trainer') {
    return new Response(JSON.stringify({ error: 'Forbidden' }), {
      status: 403, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  let body: { client_name?: string; client_email?: string }
  try {
    body = await req.json()
  } catch {
    return new Response(JSON.stringify({ error: 'Invalid JSON body' }), {
      status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  const { client_name, client_email } = body
  if (!client_name || !client_email) {
    return new Response(JSON.stringify({ error: 'client_name and client_email are required' }), {
      status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  // Generate a cryptographically random token
  const rawBytes = new Uint8Array(32)
  crypto.getRandomValues(rawBytes)
  const rawToken = Array.from(rawBytes).map(b => b.toString(16).padStart(2, '0')).join('')

  // Hash it for DB storage — raw token goes in the invite URL, hash goes in the DB
  const hashBuffer = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(rawToken))
  const tokenHash = Array.from(new Uint8Array(hashBuffer)).map(b => b.toString(16).padStart(2, '0')).join('')

  const { error: insertError } = await supabase
    .from('client_invitations')
    .insert({
      trainer_id: user.id,
      client_name,
      client_email,
      token_hash: tokenHash,
    })

  if (insertError) {
    const isPendingDuplicate = insertError.code === '23505'
    return new Response(
      JSON.stringify({ error: isPendingDuplicate ? 'pending_invite_exists' : insertError.message }),
      { status: isPendingDuplicate ? 409 : 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }

  const siteUrl = Deno.env.get('SITE_URL') ?? 'http://localhost:5173'
  const inviteUrl = `${siteUrl}/invite?token=${rawToken}`

  // TODO: send email via Resend/SendGrid when RESEND_API_KEY is configured
  // For local dev the invite URL is returned directly and shown in the UI

  return new Response(JSON.stringify({ invite_url: inviteUrl, client_email }), {
    status: 200,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  })
})
