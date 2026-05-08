import type { createServerClient } from '@supabase/ssr'
import type { Session } from '@supabase/supabase-js'
import type { Database } from '$lib/types/database'

type TypedSupabaseClient = ReturnType<typeof createServerClient<Database>>

declare global {
  namespace App {
    interface Locals {
      supabase: TypedSupabaseClient
      getSession: () => Promise<Session | null>
    }
    interface PageData {
      session: Session | null
    }
  }
}

export {}
