<script lang="ts">
  import { supabase } from '$lib/supabase'

  let email = ''
  let loading = false
  let message = ''

  async function handleLogin() {
    loading = true
    const { error } = await supabase.auth.signInWithOtp({ email })
    message = error ? error.message : 'Check your email for the login link.'
    loading = false
  }
</script>

<div class="min-h-screen bg-[#0D0D0D] flex items-center justify-center p-6">
  <div class="w-full max-w-sm">
    <p class="text-[#E5FF3A] text-xs font-semibold tracking-widest mb-2">MRAS.AI</p>
    <h1 class="text-white text-3xl font-bold mb-8">Trainer login</h1>

    <form on:submit|preventDefault={handleLogin} class="space-y-4">
      <input
        type="email"
        bind:value={email}
        placeholder="your@email.com"
        required
        class="w-full bg-[#1A1A1A] text-white border border-[#2A2A2A] rounded-lg px-4 py-3 focus:outline-none focus:border-[#E5FF3A]"
      />
      <button
        type="submit"
        disabled={loading}
        class="w-full bg-[#E5FF3A] text-[#0D0D0D] font-bold py-3 rounded-lg disabled:opacity-50"
      >
        {loading ? 'Sending...' : 'Send magic link'}
      </button>
    </form>

    {#if message}
      <p class="mt-4 text-sm text-[#666666]">{message}</p>
    {/if}
  </div>
</div>
