<script lang="ts">
  import type { Snippet } from 'svelte'

  let { children }: { children: Snippet } = $props()
</script>

<div class="min-h-screen bg-[#0D0D0D] flex">
  <nav class="w-56 border-r border-[#1A1A1A] p-6 flex flex-col gap-2">
    <p class="text-[#E5FF3A] text-xs font-semibold tracking-widest mb-6">MRAS.AI</p>
    <a href="/clients" class="text-white hover:text-[#E5FF3A] py-2 text-sm">Clients</a>
    <a href="/billing" class="text-white hover:text-[#E5FF3A] py-2 text-sm">Billing</a>
    <a href="/settings" class="text-white hover:text-[#E5FF3A] py-2 text-sm">Settings</a>
  </nav>
  <main class="flex-1 p-8">
    {@render children()}
  </main>
</div>
