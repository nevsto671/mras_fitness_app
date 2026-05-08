import { createServerClient, type CookieOptions } from '@supabase/ssr'
import { redirect, type Handle } from '@sveltejs/kit'
import { PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY } from '$env/static/public'
import type { Database } from '$lib/types/database'

const PUBLIC_ROUTES = ['/auth/login', '/auth/signup', '/auth/callback']

export const handle: Handle = async ({ event, resolve }) => {
  event.locals.supabase = createServerClient<Database>(PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY, {
    cookies: {
      getAll: () => event.cookies.getAll(),
      setAll: (cookiesToSet: { name: string; value: string; options: CookieOptions }[]) =>
        cookiesToSet.forEach(({ name, value, options }) =>
          event.cookies.set(name, value, { ...options, path: '/' })
        ),
    },
  })

  event.locals.getSession = async () => {
    const { data: { session } } = await event.locals.supabase.auth.getSession()
    return session
  }

  const session = await event.locals.getSession()
  const path = event.url.pathname
  const isPublic = PUBLIC_ROUTES.some(r => path.startsWith(r))

  if (!session && !isPublic) {
    throw redirect(303, '/auth/login')
  }

  if (session) {
    const { data } = await event.locals.supabase
      .from('users')
      .select('role')
      .eq('id', session.user.id)
      .single()

    const role = (data as { role: string } | null)?.role

    if (!role) {
      // Session JWT is valid but user doesn't exist in public.users (e.g. after db reset)
      await event.locals.supabase.auth.signOut()
      throw redirect(303, '/auth/login')
    }

    if (role === 'client') throw redirect(303, '/auth/login')
    if (role === 'trainer' && path.startsWith('/admin')) throw redirect(303, '/clients')
    if (role === 'superadmin' && !path.startsWith('/admin') && !isPublic) {
      throw redirect(303, '/admin/dashboard')
    }
  }

  return resolve(event, {
    filterSerializedResponseHeaders: (name) =>
      name === 'content-range' || name === 'x-supabase-api-version',
  })
}
