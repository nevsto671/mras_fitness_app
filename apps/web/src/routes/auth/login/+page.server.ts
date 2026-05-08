import { fail, redirect } from '@sveltejs/kit'
import type { Actions, PageServerLoad } from './$types'

export const load: PageServerLoad = async ({ locals: { getSession } }) => {
  const session = await getSession()
  if (session) throw redirect(303, '/clients')
  return {}
}

export const actions: Actions = {
  default: async ({ request, locals: { supabase } }) => {
    const form = await request.formData()
    const email = form.get('email') as string

    if (!email) return fail(400, { error: 'Email is required.' })

    const { error } = await supabase.auth.signInWithOtp({
      email,
      options: {
        emailRedirectTo: `${request.headers.get('origin')}/auth/callback`,
      },
    })

    if (error) return fail(500, { error: error.message })

    return { success: true, email }
  },
}
