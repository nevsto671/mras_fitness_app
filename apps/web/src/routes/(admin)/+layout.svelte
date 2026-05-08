<script lang="ts">
  import { goto } from '$app/navigation'
  import { user } from '$lib/stores/auth'
  import { supabase } from '$lib/supabase'

  $: if ($user === null) goto('/auth/login')
</script>

<div class="min-h-screen bg-[#0D0D0D] flex">
  <nav class="w-56 border-r border-[#1A1A1A] p-6 flex flex-col gap-2">
    <p class="text-[#AB3AFF] text-xs font-semibold tracking-widest mb-6">SUPERADMIN</p>
    <a href="/admin/dashboard" class="text-white hover:text-[#AB3AFF] py-2 text-sm">Dashboard</a>
    <a href="/admin/users" class="text-white hover:text-[#AB3AFF] py-2 text-sm">Users</a>
    <a href="/admin/revenue" class="text-white hover:text-[#AB3AFF] py-2 text-sm">Revenue</a>
    <a href="/admin/moderation" class="text-white hover:text-[#AB3AFF] py-2 text-sm">Moderation</a>
  </nav>
  <main class="flex-1 p-8">
    <slot />
  </main>
</div>
