<script lang="ts">
  import { supabase } from '$lib/supabase'
  import { onMount } from 'svelte'

  let clients: Array<{ id: string; email: string }> = []
  let loading = true

  onMount(async () => {
    const { data: assignments } = await supabase
      .from('trainer_client_assignments')
      .select('client_id')
      .eq('status', 'active')

    const ids = (assignments ?? []).map(a => a.client_id)
    if (ids.length === 0) { loading = false; return }

    const { data: users } = await supabase
      .from('users')
      .select('id, email')
      .in('id', ids)

    clients = users ?? []
    loading = false
  })
</script>

<div class="flex items-center justify-between mb-6">
  <h1 class="text-white text-2xl font-bold">Clients</h1>
  <button class="bg-[#E5FF3A] text-[#0D0D0D] text-sm font-bold px-4 py-2 rounded-lg hover:bg-[#d4ee2f]">
    + Add client
  </button>
</div>

{#if loading}
  <p class="text-[#666666] text-sm">Loading…</p>
{:else if clients.length === 0}
  <div class="bg-[#1A1A1A] rounded-lg p-8 text-center">
    <p class="text-white font-semibold mb-1">No clients yet</p>
    <p class="text-[#666666] text-sm">Invite a client to get started.</p>
  </div>
{:else}
  <ul class="space-y-2">
    {#each clients as client}
      <li>
        <a
          href="/clients/{client.id}"
          class="flex items-center justify-between bg-[#1A1A1A] rounded-lg px-4 py-3 border border-transparent hover:border-[#E5FF3A] transition-colors"
        >
          <span class="text-white text-sm">{client.email}</span>
          <span class="text-[#666666] text-xs">→</span>
        </a>
      </li>
    {/each}
  </ul>
{/if}
