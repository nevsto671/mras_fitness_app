<script lang="ts">
  import { enhance } from '$app/forms'
  import type { ActionData } from './$types'

  export let form: ActionData
</script>

<div class="min-h-screen bg-[#0D0D0D] flex items-center justify-center p-6">
  <div class="w-full max-w-sm">
    <p class="text-[#E5FF3A] text-xs font-semibold tracking-widest mb-2">MRAS.AI</p>
    <h1 class="text-white text-3xl font-bold mb-1">Start your free trial</h1>
    <p class="text-[#666666] text-sm mb-8">14 days free. No card required.</p>

    {#if form?.success}
      <div class="bg-[#1A1A1A] rounded-lg p-6 text-center">
        <p class="text-[#E5FF3A] text-2xl mb-2">✓</p>
        <p class="text-white font-semibold mb-1">Check your inbox</p>
        <p class="text-[#666666] text-sm">We sent a login link to <span class="text-white">{form.email}</span></p>
      </div>
    {:else}
      <form method="POST" use:enhance class="space-y-4">
        <div>
          <label for="name" class="text-[#666666] text-xs tracking-widest block mb-1">YOUR NAME</label>
          <input
            id="name"
            name="name"
            type="text"
            placeholder="Blake Smith"
            required
            class="w-full bg-[#1A1A1A] text-white border border-[#2A2A2A] rounded-lg px-4 py-3 focus:outline-none focus:border-[#E5FF3A]"
          />
        </div>
        <div>
          <label for="email" class="text-[#666666] text-xs tracking-widest block mb-1">EMAIL</label>
          <input
            id="email"
            name="email"
            type="email"
            placeholder="blake@gym.com"
            required
            class="w-full bg-[#1A1A1A] text-white border border-[#2A2A2A] rounded-lg px-4 py-3 focus:outline-none focus:border-[#E5FF3A]"
          />
        </div>

        {#if form?.error}
          <p class="text-red-400 text-sm">{form.error}</p>
        {/if}

        <button
          type="submit"
          class="w-full bg-[#E5FF3A] text-[#0D0D0D] font-bold py-3 rounded-lg hover:bg-[#d4ee2f] transition-colors"
        >
          Send magic link
        </button>
      </form>

      <p class="mt-6 text-center text-[#666666] text-sm">
        Already have an account?
        <a href="/auth/login" class="text-[#E5FF3A] hover:underline">Log in</a>
      </p>

      <p class="mt-6 text-center text-[#444444] text-xs">
        $9.99/month after trial · $1.99/month per client
      </p>
    {/if}
  </div>
</div>
