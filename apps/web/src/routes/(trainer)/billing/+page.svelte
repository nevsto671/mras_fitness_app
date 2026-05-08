<script lang="ts">
  import { supabase } from '$lib/supabase'
  import { onMount } from 'svelte'

  let subscription: { status: string; seat_count: number; current_period_end: string | null } | null = null

  onMount(async () => {
    const { data } = await supabase
      .from('subscriptions')
      .select('status, seat_count, current_period_end')
      .single()

    subscription = data
  })

  $: monthlyCost = subscription ? 9.99 + (subscription.seat_count - 1) * 1.99 : 0
</script>

<h1 class="text-white text-2xl font-bold mb-6">Billing</h1>

{#if subscription}
  <div class="bg-[#1A1A1A] rounded-lg p-6 space-y-4">
    <div class="flex justify-between">
      <span class="text-[#666666] text-sm">Status</span>
      <span class="text-white text-sm capitalize">{subscription.status}</span>
    </div>
    <div class="flex justify-between">
      <span class="text-[#666666] text-sm">Active clients</span>
      <span class="text-white text-sm">{subscription.seat_count}</span>
    </div>
    <div class="flex justify-between">
      <span class="text-[#666666] text-sm">Monthly total</span>
      <span class="text-[#E5FF3A] text-sm font-bold">${monthlyCost.toFixed(2)}</span>
    </div>
  </div>
{:else}
  <p class="text-[#666666]">No subscription found.</p>
{/if}
