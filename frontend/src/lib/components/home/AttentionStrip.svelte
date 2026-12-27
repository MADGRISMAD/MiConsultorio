<script lang="ts">
  import { onMount } from 'svelte';
  import { notificationsApi } from '$lib/api/waitlist';
  import { session } from '$lib/session.svelte';
  import { PERMISSIONS } from '$lib/types';
  import type { Appt } from '$lib/types/agenda';
  import Icon from '../ui/Icon.svelte';
  let { today = [], tomorrow = [], now = Date.now() }: { today?: Appt[]; tomorrow?: Appt[]; now?: number } = $props();
  let unread = $state(0);
  onMount(() => {
    const refresh = () => notificationsApi.count().then((n) => (unread = n), () => {});
    refresh();
    const timer = setInterval(refresh, 30000);
    return () => clearInterval(timer);
  });
  const waiting = $derived(today.filter((a) => a.status === 'arrived' && a.arrived_at && now - Date.parse(a.arrived_at) > 15 * 60000));
  const unregistered = $derived(today.filter((a) => !a.patient_id && ['scheduled', 'confirmed', 'arrived', 'in_progress'].includes(a.status)));
  const confirming = $derived([...today, ...tomorrow].filter((a) => a.status === 'scheduled'));
  const items = $derived([
    { count: waiting.length, label: 'en espera más de 15 min', href: '/en-proceso' },
    { count: session.has(PERMISSIONS.adminHistorials) ? unregistered.length : 0, label: 'sin paciente registrado', href: unregistered[0] ? `/pacientes/nuevo?cita=${encodeURIComponent(unregistered[0].id)}` : '' },
    { count: session.has(PERMISSIONS.adminAppointments) ? confirming.length : 0, label: 'por confirmar hoy o mañana', href: confirming[0] ? `/admin/navegar-citas?cita=${encodeURIComponent(confirming[0].id)}` : '' },
    { count: unread, label: 'avisos sin leer', href: '/avisos' }
  ].filter((i) => i.count > 0).slice(0, 3));
</script>

{#if items.length}
  <section aria-label="Requiere atención" class="flex flex-wrap items-center gap-x-6 gap-y-1 rounded-2xl bg-app-surface px-5 py-2.5 sm:px-6">
    <p class="flex items-center gap-2 text-[15px] font-semibold text-app-warning"><Icon name="alert" size={18} />Requiere atención</p>
    <ul class="flex flex-wrap gap-x-6" aria-live="polite">
      {#each items as item}
        <li>
          <a href={item.href} class="flex min-h-11 items-center gap-1.5 text-[15px] text-app-ink hover:underline">
            <strong class="cifra">{item.count}</strong> {item.label}
          </a>
        </li>
      {/each}
    </ul>
  </section>
{/if}
