<script lang="ts">
  import { supabase } from '$lib/supabase'
  import { onMount } from 'svelte'

  let clients: Array<{ id: string; email: string }> = []

  onMount(async () => {
    const { data } = await supabase
      .from('trainer_client_assignments')
      .select('client:client_id(id, email)')
      .eq('status', 'active')

    clients = (data ?? []).map(r => r.client as { id: string; email: string })
  })
</script>

<h1 class="text-white text-2xl font-bold mb-6">Clients</h1>

{#if clients.length === 0}
  <p class="text-[#666666]">No clients yet.</p>
{:else}
  <ul class="space-y-2">
    {#each clients as client}
      <li>
        <a
          href="/clients/{client.id}"
          class="block bg-[#1A1A1A] rounded-lg px-4 py-3 text-white hover:border-[#E5FF3A] border border-transparent"
        >
          {client.email}
        </a>
      </li>
    {/each}
  </ul>
{/if}
