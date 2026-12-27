<script lang="ts">
  import { canChangeStatus } from '$lib/components/agenda/util';
  import { ymd } from '$lib/dates';
  import SectionTabs from '$lib/components/nav/SectionTabs.svelte';
  import { AGENDA_TABS } from '$lib/components/nav/tabs';
  import { Loader } from '$lib/loader.svelte';
  import Alert from '$lib/components/ui/Alert.svelte';
  import { onDestroy, onMount } from 'svelte';
  import { agendaApi } from '$lib/api/agenda';
  import { Op } from '$lib/op.svelte';
  import { session } from '$lib/session.svelte';
  import { toast } from '$lib/toast.svelte';
  import type { Appt, ApptStatus } from '$lib/types/agenda';
  import Guard from '$lib/components/Guard.svelte';
  import EmptyState from '$lib/components/ui/EmptyState.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';
  import LoadingRows from '$lib/components/ui/LoadingRows.svelte';
  import PageHeader from '$lib/components/ui/PageHeader.svelte';

  let list = $state<Appt[]>([]);
  const ld = new Loader('No se pudo cargar el panel.');
  let now = $state(Date.now());
  let busy = $state('');
  const op = new Op();
  let timer: ReturnType<typeof setInterval> | undefined;
  let tick: ReturnType<typeof setInterval> | undefined;


  async function load() {
    const d = new Date();
    const back = new Date(d.getTime() - 2 * 86400000);
    await ld.run(async () => {
      list = await agendaApi.list({ from: ymd(back), to: ymd(d) });
    });
  }
  onMount(() => {
    load();
    timer = setInterval(load, 30000);
    tick = setInterval(() => (now = Date.now()), 15000);
  });
  onDestroy(() => {
    clearInterval(timer);
    clearInterval(tick);
  });

  const waiting = $derived(list.filter((a) => a.status === 'arrived').sort((a, b) => (a.arrived_at ?? '').localeCompare(b.arrived_at ?? '')));
  const inRoom = $derived(list.filter((a) => a.status === 'in_progress').sort((a, b) => (a.started_at ?? '').localeCompare(b.started_at ?? '')));
  const today = $derived(ymd(new Date(now)));
  const next = $derived(
    list
      .filter((a) => (a.status === 'confirmed' || a.status === 'scheduled') && a.date === today && a.starts_at && Date.parse(a.starts_at) > now - 15 * 60000)
      .sort((a, b) => a.startHour.localeCompare(b.startHour))
      .slice(0, 6)
  );

  function since(iso: string | null): string {
    if (!iso) return '';
    const m = Math.max(0, Math.floor((now - Date.parse(iso)) / 60000));
    if (m < 1) return 'hace un momento';
    if (m < 60) return `${m} min`;
    return `${Math.floor(m / 60)} h ${m % 60} min`;
  }
  const name = (a: Appt) => `${a.names} ${a.last_names}`.trim();
  const canExpedient = $derived(session.has('navHistorials') || session.has('adminHistorials'));

  async function move(a: Appt, to: ApptStatus) {
    busy = a.id;
    const ok = await op.run(async () => {
      const r = await agendaApi.setStatus(a.id, to);
      if (r.charge) toast.show('Consulta enviada a caja');
    });
    busy = '';
    if (ok) await load();
    else toast.show(op.message, 'error');
  }
</script>

<svelte:head><title>En proceso · Caresia</title></svelte:head>

<Guard title="En proceso" permissions={['navAppointments', 'adminAppointments']}>
  <SectionTabs tabs={AGENDA_TABS} label="Agenda" />
  <PageHeader title="En proceso" subtitle="Quién está en el consultorio ahora: en espera y en consulta. Se actualiza solo." />

  {#if ld.error}<Alert class="mb-4">{ld.error}</Alert>{/if}

  {#if ld.loading}
    <div class="card"><LoadingRows /></div>
  {:else}
    <div class="grid grid-cols-1 gap-x-10 gap-y-9 lg:grid-cols-2">
      {#each [{ title: 'En espera', icon: 'clock', items: waiting, to: 'in_progress' as ApptStatus, action: 'Pasar a consulta', time: 'arrived_at', empty: 'Nadie esperando.' }, { title: 'En consulta', icon: 'stethoscope', items: inRoom, to: 'completed' as ApptStatus, action: 'Terminar consulta', time: 'started_at', empty: 'Nadie en consulta.' }] as col}
        <section aria-label={col.title}>
          <h2 class="display flex items-baseline justify-between border-b border-app-ink pb-2.5 text-2xl">{col.title}<span class="cifra font-body text-xl" data-testid="count-{col.to}">{col.items.length}</span></h2>
          {#if col.items.length === 0}
            <p class="py-5 text-[15px] text-app-muted">{col.empty}</p>
          {:else}
            <ul class="divide-y divide-app-ink/12">
              {#each col.items as a (a.id)}
                <li class="py-4">
                  <div class="flex flex-wrap items-start justify-between gap-2">
                    <div class="min-w-0">
                      <p class="truncate text-lg font-semibold leading-snug">{name(a)}</p>
                      <p class="mt-0.5 text-sm text-app-muted">{a.startHour} · {a.service_name || a.details || 'Cita'}{a.professional_name ? ` · ${a.professional_name}` : ''}{a.room ? ` · ${a.room}` : ''}</p>
                    </div>
                    <span class="cifra whitespace-nowrap text-[15px] {col.to === 'in_progress' ? 'text-app-warning' : 'text-app-primary'}">{since(a[col.time as 'arrived_at' | 'started_at'])}</span>
                  </div>
                  <div class="mt-3 flex flex-wrap gap-2">
                    {#if a.patient_id && canExpedient}<a class="btn-secondary" href="/pacientes/{a.patient_id}">Expediente</a>{/if}
                    {#if canChangeStatus(a)}<button type="button" class="btn-primary" disabled={busy === a.id} onclick={() => move(a, col.to)}>{col.action}</button>{/if}
                  </div>
                </li>
              {/each}
            </ul>
          {/if}
        </section>
      {/each}
    </div>

    <section class="mt-10" aria-label="Próximas citas de hoy">
      <h2 class="display border-b border-app-ink/14 pb-2.5 text-2xl">Por llegar hoy</h2>
      {#if next.length === 0}
        <p class="py-5 text-[15px] text-app-muted">No hay más citas pendientes hoy.</p>
      {:else}
        <ul class="divide-y divide-app-ink/12">
          {#each next as a (a.id)}
            <li class="flex items-center justify-between gap-3 py-2 text-[15px]"><span class="flex min-w-0 items-baseline gap-4"><strong class="cifra w-14 flex-none text-lg">{a.startHour}</strong><span class="truncate font-semibold">{name(a)}</span></span>
              {#if canChangeStatus(a)}<button type="button" class="btn-secondary whitespace-nowrap" disabled={busy === a.id} onclick={() => move(a, 'arrived')}>Ya llegó</button>{/if}</li>
          {/each}
        </ul>
      {/if}
    </section>

    {#if waiting.length === 0 && inRoom.length === 0 && next.length === 0}
      <div class="mt-6"><EmptyState icon="check" title="Consultorio tranquilo" text="Cuando alguien llegue a su cita aparecerá aquí." /></div>
    {/if}
  {/if}
</Guard>
