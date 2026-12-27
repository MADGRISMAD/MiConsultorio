<script lang="ts">
  import { PASSWORD_MAX, PASSWORD_MIN } from '$lib/limits';
  import OpError from '$lib/components/ui/OpError.svelte';
  import { goto } from '$app/navigation';
  import { api } from '$lib/api';
  import { summarizeHours } from '$lib/clinic';
  import { Op } from '$lib/op.svelte';
  import { session } from '$lib/session.svelte';
  import { theme } from '$lib/theme.svelte';
  import { CLINIC_KINDS, CLINIC_ROLES, ROLES, type ClinicKind, type ClinicRole, type ClinicSettings, type Person, type Seats } from '$lib/types';
  import Spinner from '$lib/components/Spinner.svelte';
  import ClinicFields from '$lib/components/setup/ClinicFields.svelte';
  import HoursEditor from '$lib/components/setup/HoursEditor.svelte';
  import SpecialtyPicker from '$lib/components/setup/SpecialtyPicker.svelte';
  import Avatar from '$lib/components/ui/Avatar.svelte';
  import Brand from '$lib/components/ui/Brand.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';
  import Lamina from '$lib/landing/Lamina.svelte';
  import { LAMINA_GIRO } from '$lib/laminas';

  const steps = ['Tu consultorio', 'Datos', 'Horario', 'Equipo', 'Listo'];
  let step = $state(0);

  // ---- guard: only a clinic administrator sees the wizard ----
  $effect(() => {
    if (session.status === 'anonymous') goto('/login', { replaceState: true });
    else if (session.status === 'authenticated') {
      if (session.isPlatform || session.user?.role !== 'admin') goto(session.home, { replaceState: true });
      else if (!session.user.setupPending) goto('/ajustes?s=negocio', { replaceState: true });
    }
  });
  $effect(() => {
    if (session.status === 'authenticated') void session.loadClinic();
  });

  // ---- draft, filled once from the saved clinic ----
  let ready = $state(false);
  let kind = $state<ClinicKind>('GENERAL_MEDICAL');
  let specialties = $state<ClinicKind[]>([]);
  let name = $state('');
  let phone = $state('');
  let address = $state('');
  let image = $state('');
  let settings = $state<ClinicSettings>({ hours: {} as ClinicSettings['hours'], appointment_minutes: 30 });
  $effect(() => {
    const c = session.clinic;
    if (!c || ready) return;
    ({ kind, name } = c);
    specialties = [...c.specialties];
    phone = c.phone_number;
    address = c.address;
    image = c.image_url ?? '';
    settings = structuredClone($state.snapshot(c.settings));
    ready = true;
  });

  // ---- team step ----
  let seats = $state<Seats | null>(null);
  let added = $state<Person[]>([]);
  let member = $state({ name: '', email: '', username: '', password: '', role: 'reception' as ClinicRole });
  const addOp = new Op();
  $effect(() => {
    if (step === 3 && !seats) api.team().then((t) => (seats = t.seats), () => {});
  });
  async function addMember(e: SubmitEvent) {
    e.preventDefault();
    const m = { ...member, phone: '' };
    if (!(await addOp.run(async () => added.push((await api.addMember(m)).person)))) return;
    member = { name: '', email: '', username: '', password: '', role: member.role };
    seats = (await api.team()).seats;
  }

  // ---- navigation: each step saves what it collected ----
  const op = new Op();
  async function next() {
    const ok = await op.run(async () => {
      let saved = null;
      if (step === 0) saved = await api.updateClinic({ kind, specialties });
      else if (step === 1) saved = await api.updateClinic({ name, phone_number: phone, address, image_url: image });
      else if (step === 2) saved = await api.updateClinic({ settings: $state.snapshot(settings) });
      if (saved) session.setClinic(saved);
    });
    if (ok) step += 1;
  }
  async function finish() {
    if (await op.run(async () => session.setUser(await api.completeSetup()))) await goto('/', { replaceState: true });
  }

  const valid = $derived(step !== 1 || name.trim().length >= 2);
  const lamina = $derived(LAMINA_GIRO[kind]);
  const mainLabel = $derived(CLINIC_KINDS[kind].label);
</script>

<svelte:head><title>Configura tu consultorio · Caresia</title></svelte:head>

{#if session.status !== 'authenticated' || !ready}
  <Spinner />
{:else}
  <div class="app fixed inset-0 overflow-y-auto lg:grid lg:grid-cols-[minmax(0,1fr)_minmax(0,1.9fr)]" data-theme={theme.mode}>
    <!-- la lámina del giro elegido: cambia en el momento en que se elige -->
    <aside class="sticky top-0 hidden h-dvh flex-col bg-app-surface p-10 lg:flex" aria-hidden="true">
      <div class="min-h-0 flex-1">
        {#key lamina.n}<Lamina {...lamina} modo="carga" prioridad class="h-full w-full object-contain" />{/key}
      </div>
      <p class="display mt-6 text-2xl">{mainLabel}</p>
    </aside>

    <div class="mx-auto flex min-h-dvh w-full max-w-3xl flex-col px-5 py-6 sm:px-10">
      <header class="flex items-center justify-between">
        <a href="/" aria-label="Caresia"><Brand size={30} class="text-base" /></a>
        <div class="flex items-center gap-1">
          <button type="button" class="icon-btn" aria-label={theme.mode === 'dark' ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro'} onclick={() => theme.toggle()}><Icon name={theme.mode === 'dark' ? 'sun' : 'moon'} size={20} /></button>
          {#if step < steps.length - 1}
            <button type="button" class="btn-ghost" onclick={finish} disabled={op.phase === 'loading'}>Configurar después</button>
          {/if}
        </div>
      </header>

      <div class="mt-8" role="progressbar" aria-valuemin="1" aria-valuemax={steps.length} aria-valuenow={step + 1} aria-valuetext={steps[step]} aria-label="Progreso de la configuración">
        <ol class="flex gap-2">
          {#each steps as label, i}
            <li class="min-w-0 flex-1 border-t-2 pt-2 text-[13px] transition-colors {i <= step ? 'border-app-primary' : 'border-app-ink/14'} {i === step ? 'font-semibold' : 'text-app-muted'}"><span class="whitespace-nowrap {i === step ? '' : 'max-sm:invisible'}">{label}</span></li>
          {/each}
        </ol>
      </div>

      <main class="page-in flex-1 py-9" aria-live="polite">
        {#if step === 0}
          <h1 class="display text-[2.125rem] leading-[1.08] sm:text-[2.5rem]">Bienvenido a Caresia</h1>
          <p class="mb-8 mt-2.5 text-[15px] text-app-muted">En unos minutos dejamos tu consultorio listo para atender. Empecemos por conocerlo.</p>
          <SpecialtyPicker bind:kind bind:specialties />
        {:else if step === 1}
          <h1 class="display text-[2.125rem] leading-[1.08] sm:text-[2.5rem]">Datos del consultorio</h1>
          <p class="mb-8 mt-2.5 text-[15px] text-app-muted">Aparecen en tu panel y en tus documentos. Podrás cambiarlos cuando quieras.</p>
          <ClinicFields bind:name bind:phone bind:address bind:image />
        {:else if step === 2}
          <h1 class="display text-[2.125rem] leading-[1.08] sm:text-[2.5rem]">Horario y citas</h1>
          <p class="mb-8 mt-2.5 text-[15px] text-app-muted">Ayuda a agendar sin empalmes y avisa cuando una cita cae fuera de horario.</p>
          <HoursEditor bind:settings />
        {:else if step === 3}
          <h1 class="display text-[2.125rem] leading-[1.08] sm:text-[2.5rem]">Tu equipo</h1>
          <p class="mb-2 mt-3 text-[15px] text-app-muted">Agrega a quienes van a usar Caresia. Cada quien ve solo lo que le toca. Este paso es opcional: puedes hacerlo después en <strong class="font-semibold text-app-ink">Equipo</strong>.</p>
          {#if seats}
            <p class="mb-5 text-sm text-app-muted">Plan {seats.plan_name}: {seats.used_doctors} de {seats.max_doctors ?? '∞'} especialistas · {seats.used_reception} de {seats.max_reception ?? '∞'} recepcionistas · {seats.used_cashiers} de {seats.max_cashiers ?? '∞'} cajeros.</p>
          {/if}

          {#if added.length}
            <ul class="mb-5 divide-y divide-app-ink/8 rounded-xl border border-app-ink/10">
              {#each added as p (p.id)}
                <li class="flex items-center gap-3 px-4 py-3">
                  <Avatar name={p.name} size={36} />
                  <span class="min-w-0 flex-1"><span class="block truncate text-sm font-semibold">{p.name}</span><span class="block truncate text-xs text-app-muted">{p.email}</span></span>
                  <span class="pill pill-ok"><Icon name="check" size={12} stroke={2.6} />{ROLES[p.role].short}</span>
                </li>
              {/each}
            </ul>
          {/if}

          <form class="grid gap-4 rounded-2xl bg-app-surface p-5 sm:grid-cols-2" onsubmit={addMember}>
            <div class="sm:col-span-2"><label class="label" for="w-name">Nombre completo</label><input id="w-name" class="field" bind:value={member.name} required minlength="2" autocomplete="off" /></div>
            <div><label class="label" for="w-email">Correo</label><input id="w-email" class="field" type="email" bind:value={member.email} required autocomplete="off" /></div>
            <div><label class="label" for="w-user">Usuario</label><input id="w-user" class="field" bind:value={member.username} required minlength="3" pattern="[A-Za-z0-9._\-]+" title="Letras, números, punto, guion y guion bajo" autocomplete="off" /></div>
            <div><label class="label" for="w-pass">Contraseña inicial</label><input id="w-pass" class="field" type="password" bind:value={member.password} required minlength={PASSWORD_MIN} maxlength={PASSWORD_MAX} autocomplete="new-password" /></div>
            <div>
              <label class="label" for="w-role">Rol</label>
              <select id="w-role" class="field" bind:value={member.role}>{#each CLINIC_ROLES as r}<option value={r}>{ROLES[r].label}</option>{/each}</select>
            </div>
            <p class="text-xs text-app-muted sm:col-span-2">{ROLES[member.role].about}</p>
            <OpError op={addOp} class="sm:col-span-2" />
            <div class="sm:col-span-2"><button type="submit" class="btn-secondary" disabled={addOp.phase === 'loading'}>{#if addOp.phase === 'loading'}<span class="spin"></span>{:else}<Icon name="user-plus" size={17} />{/if}Agregar a la lista</button></div>
          </form>
        {:else}
          <h1 class="display text-[2.125rem] leading-[1.08] sm:text-[2.5rem]">Tu consultorio está listo</h1>
          <p class="mb-7 mt-2.5 text-[15px] text-app-muted">Así quedó tu consultorio. Todo se puede cambiar después en <strong class="font-semibold text-app-ink">Ajustes</strong>.</p>
          <dl class="grid gap-x-8 gap-y-5 border-y border-app-ink/14 py-6 text-[15px] sm:grid-cols-2">
            <div><dt class="section-title">Consultorio</dt><dd class="mt-1 font-semibold">{name}</dd></div>
            <div><dt class="section-title">Giro</dt><dd class="mt-1 font-semibold">{mainLabel}{specialties.length ? ` + ${specialties.map((s) => CLINIC_KINDS[s].label).join(', ')}` : ''}</dd></div>
            <div><dt class="section-title">Horario</dt><dd class="mt-1">{summarizeHours(settings)}</dd></div>
            <div><dt class="section-title">Citas de</dt><dd class="mt-1">{settings.appointment_minutes} minutos</dd></div>
            <div class="sm:col-span-2"><dt class="section-title">Equipo agregado</dt><dd class="mt-1">{added.length ? added.map((p) => p.name).join(', ') : 'Solo tú por ahora'}</dd></div>
          </dl>
          <h2 class="mt-7 font-semibold">Para empezar</h2>
          <ul class="mt-3 grid gap-3 text-[15px]">
            <li class="flex items-center gap-3"><Icon name="folder" size={19} class="flex-none text-app-primary" />Registra a tus pacientes</li>
            <li class="flex items-center gap-3"><Icon name="calendar" size={19} class="flex-none text-app-primary" />Agenda tu primera cita</li>
            <li class="flex items-center gap-3"><Icon name="users" size={19} class="flex-none text-app-primary" />Ajusta roles en Equipo</li>
          </ul>
        {/if}

        <OpError op={op} class="mt-6" />
      </main>

      <footer class="sticky bottom-0 -mx-5 flex items-center gap-3 border-t border-app-ink/14 bg-app-panel px-5 py-4 sm:-mx-10 sm:px-10">
        {#if step > 0 && step < steps.length - 1}
          <button type="button" class="btn-ghost" onclick={() => (step -= 1)} disabled={op.phase === 'loading'}><Icon name="arrow-left" size={17} />Atrás</button>
        {/if}
        <span class="flex-1"></span>
        {#if step < steps.length - 1}
          <button type="button" class="btn-primary min-h-12 !px-7" onclick={next} disabled={!valid || op.phase === 'loading'}>
            {#if op.phase === 'loading'}<span class="spin"></span>{/if}{step === 3 && added.length === 0 ? 'Omitir por ahora' : 'Continuar'}<Icon name="arrow-right" size={17} />
          </button>
        {:else}
          <button type="button" class="btn-primary min-h-12 !px-7" onclick={finish} disabled={op.phase === 'loading'}>
            {#if op.phase === 'loading'}<span class="spin"></span>{/if}Ir a mi consultorio<Icon name="arrow-right" size={17} />
          </button>
        {/if}
      </footer>
    </div>
  </div>
{/if}
