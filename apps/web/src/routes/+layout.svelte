<script lang="ts">
  import { onMount } from 'svelte'
  import { supabase } from '$lib/supabase'
  import { user, session } from '$lib/stores/auth'
  import '../app.css'

  onMount(() => {
    supabase.auth.getSession().then(({ data }) => {
      session.set(data.session)
      user.set(data.session?.user ?? null)
    })

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_, s) => {
      session.set(s)
      user.set(s?.user ?? null)
    })

    return () => subscription.unsubscribe()
  })
</script>

<slot />
