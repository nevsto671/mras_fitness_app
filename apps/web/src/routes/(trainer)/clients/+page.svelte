<script lang="ts">
  import { supabase } from '$lib/supabase'
  import { onMount } from 'svelte'

  type Client = { id: string; email: string }
  type Invitation = { id: string; client_name: string; client_email: string; created_at: string }

  let clients: Client[] = []
  let invitations: Invitation[] = []
  let loading = true

  // Modal state
  let showModal = false
  let inviteName = ''
  let inviteEmail = ''
  let inviteLoading = false
  let inviteError = ''
  let inviteUrl = ''

  onMount(async () => {
    await Promise.all([loadClients(), loadInvitations()])
    loading = false
  })

  async function loadClients() {
    const { data: assignments } = await supabase
      .from('trainer_client_assignments')
      .select('client_id')
      .eq('status', 'active')

    const ids = (assignments ?? []).map(a => a.client_id)
    if (ids.length === 0) return

    const { data: users } = await supabase
      .from('users')
      .select('id, email')
      .in('id', ids)

    clients = users ?? []
  }

  async function loadInvitations() {
    const { data } = await supabase
      .from('client_invitations')
      .select('id, client_name, client_email, created_at')
      .eq('status', 'pending')
      .order('created_at', { ascending: false })

    invitations = data ?? []
  }

  async function sendInvite() {
    inviteError = ''
    inviteUrl = ''
    if (!inviteName.trim() || !inviteEmail.trim()) {
      inviteError = 'Name and email are required.'
      return
    }

    inviteLoading = true
    const { data, error } = await supabase.functions.invoke('send-client-invite', {
      body: { client_name: inviteName.trim(), client_email: inviteEmail.trim() },
    })
    inviteLoading = false

    if (error || !data?.invite_url) {
      inviteError = data?.error === 'pending_invite_exists'
        ? 'A pending invite already exists for this email.'
        : 'Failed to create invite. Please try again.'
      return
    }

    inviteUrl = data.invite_url
    await loadInvitations()
  }

  function closeModal() {
    showModal = false
    inviteName = ''
    inviteEmail = ''
    inviteError = ''
    inviteUrl = ''
  }

  async function revokeInvite(id: string) {
    await supabase
      .from('client_invitations')
      .update({ status: 'revoked' })
      .eq('id', id)
    invitations = invitations.filter(i => i.id !== id)
  }

  function copyLink() {
    navigator.clipboard.writeText(inviteUrl)
  }
</script>

<div class="flex items-center justify-between mb-6">
  <h1 class="text-white text-2xl font-bold">Clients</h1>
  <button
    onclick={() => showModal = true}
    class="bg-[#E5FF3A] text-[#0D0D0D] text-sm font-bold px-4 py-2 rounded-lg hover:bg-[#d4ee2f] transition-colors"
  >
    + Add client
  </button>
</div>

{#if loading}
  <p class="text-[#666666] text-sm">Loading…</p>
{:else}
  {#if clients.length > 0}
    <ul class="space-y-2 mb-8">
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

  {#if invitations.length > 0}
    <h2 class="text-[#666666] text-xs font-semibold tracking-widest uppercase mb-3">Pending invites</h2>
    <ul class="space-y-2 mb-8">
      {#each invitations as inv}
        <li class="flex items-center justify-between bg-[#1A1A1A] rounded-lg px-4 py-3">
          <div>
            <p class="text-white text-sm">{inv.client_name}</p>
            <p class="text-[#666666] text-xs">{inv.client_email}</p>
          </div>
          <button
            onclick={() => revokeInvite(inv.id)}
            class="text-[#666666] hover:text-red-400 text-xs transition-colors"
          >
            Revoke
          </button>
        </li>
      {/each}
    </ul>
  {/if}

  {#if clients.length === 0 && invitations.length === 0}
    <div class="bg-[#1A1A1A] rounded-lg p-8 text-center">
      <p class="text-white font-semibold mb-1">No clients yet</p>
      <p class="text-[#666666] text-sm">Click + Add client to send your first invite.</p>
    </div>
  {/if}
{/if}

<!-- Invite modal -->
{#if showModal}
  <!-- svelte-ignore a11y_click_outside -->
  <div
    role="dialog"
    aria-modal="true"
    class="fixed inset-0 bg-black/60 flex items-center justify-center z-50"
    onclick={(e) => { if (e.target === e.currentTarget) closeModal() }}
  >
    <div class="bg-[#1A1A1A] rounded-xl p-6 w-full max-w-md mx-4">
      <h2 class="text-white text-lg font-bold mb-5">Invite a client</h2>

      {#if !inviteUrl}
        <div class="space-y-4">
          <div>
            <label class="text-[#666666] text-xs uppercase tracking-widest block mb-1">Client name</label>
            <input
              type="text"
              bind:value={inviteName}
              placeholder="Jane Smith"
              class="w-full bg-[#0D0D0D] text-white text-sm rounded-lg px-4 py-3 border border-[#333] focus:border-[#E5FF3A] focus:outline-none"
            />
          </div>
          <div>
            <label class="text-[#666666] text-xs uppercase tracking-widest block mb-1">Email</label>
            <input
              type="email"
              bind:value={inviteEmail}
              placeholder="jane@example.com"
              class="w-full bg-[#0D0D0D] text-white text-sm rounded-lg px-4 py-3 border border-[#333] focus:border-[#E5FF3A] focus:outline-none"
            />
          </div>

          {#if inviteError}
            <p class="text-red-400 text-sm">{inviteError}</p>
          {/if}

          <div class="flex gap-3 pt-2">
            <button
              onclick={closeModal}
              class="flex-1 text-[#666666] text-sm py-3 rounded-lg border border-[#333] hover:border-[#666] transition-colors"
            >
              Cancel
            </button>
            <button
              onclick={sendInvite}
              disabled={inviteLoading}
              class="flex-1 bg-[#E5FF3A] text-[#0D0D0D] text-sm font-bold py-3 rounded-lg hover:bg-[#d4ee2f] disabled:opacity-50 transition-colors"
            >
              {inviteLoading ? 'Sending…' : 'Send invite'}
            </button>
          </div>
        </div>
      {:else}
        <div class="space-y-4">
          <p class="text-[#666666] text-sm">Invite created for <span class="text-white">{inviteEmail}</span>. Share this link:</p>
          <div class="bg-[#0D0D0D] rounded-lg px-4 py-3 flex items-center gap-3">
            <span class="text-[#E5FF3A] text-xs break-all flex-1">{inviteUrl}</span>
            <button onclick={copyLink} class="text-[#666666] hover:text-white text-xs shrink-0">Copy</button>
          </div>
          <p class="text-[#666666] text-xs">Expires in 7 days. Client will complete onboarding in the mobile app.</p>
          <button
            onclick={closeModal}
            class="w-full bg-[#E5FF3A] text-[#0D0D0D] text-sm font-bold py-3 rounded-lg hover:bg-[#d4ee2f] transition-colors"
          >
            Done
          </button>
        </div>
      {/if}
    </div>
  </div>
{/if}
