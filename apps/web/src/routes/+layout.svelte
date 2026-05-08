<script lang="ts">
  import { invalidate } from '$app/navigation'
  import { onMount } from 'svelte'
  import { supabase } from '$lib/supabase'
  import type { Snippet } from 'svelte'
  import '../app.css'

  let { data, children }: {
    data: { session: import('@supabase/supabase-js').Session | null }
    children: Snippet
  } = $props()

  onMount(() => {
    const { data: { subscription } } = supabase.auth.onAuthStateChange((event) => {
      if (event === 'SIGNED_IN' || event === 'SIGNED_OUT' || event === 'TOKEN_REFRESHED') {
        invalidate('supabase:auth')
      }
    })
    return () => subscription.unsubscribe()
  })
</script>

{@render children()}
