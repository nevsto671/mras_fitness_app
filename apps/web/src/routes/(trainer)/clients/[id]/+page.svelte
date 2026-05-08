<script lang="ts">
  import { page } from '$app/stores'
</script>

<div>
  <h1 class="text-white text-2xl font-bold mb-6">Client</h1>
  <nav class="flex gap-4 mb-6">
    <a href="/clients/{$page.params.id}/plan" class="text-[#E5FF3A] text-sm">Plan</a>
    <a href="/clients/{$page.params.id}/checkins" class="text-[#666666] text-sm hover:text-white">Check-ins</a>
  </nav>
  <slot />
</div>
