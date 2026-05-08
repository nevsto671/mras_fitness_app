import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
)

const EXPO_PUSH_URL = 'https://exp.host/--/api/v2/push/send'

Deno.serve(async (req) => {
  const { user_id, title, body, data } = await req.json()

  const { data: user } = await supabase
    .from('users')
    .select('expo_push_token')
    .eq('id', user_id)
    .single()

  if (!user?.expo_push_token) {
    return new Response(JSON.stringify({ error: 'No push token' }), { status: 400 })
  }

  const res = await fetch(EXPO_PUSH_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Accept-Encoding': 'gzip, deflate',
      'Authorization': `Bearer ${Deno.env.get('EXPO_ACCESS_TOKEN')}`,
    },
    body: JSON.stringify({
      to: user.expo_push_token,
      title,
      body,
      data: data ?? {},
      sound: 'default',
    }),
  })

  const result = await res.json()
  return new Response(JSON.stringify(result), { status: 200 })
})
