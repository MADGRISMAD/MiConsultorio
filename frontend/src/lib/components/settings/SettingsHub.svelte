<script lang="ts">
  import Alert from '$lib/components/ui/Alert.svelte';
  import { untrack } from 'svelte';
  import { goto } from '$app/navigation';
  import { page } from '$app/state';
  import { api } from '$lib/api';
  import { Op } from '$lib/op.svelte';
  import { session } from '$lib/session.svelte';
  import { toast } from '$lib/toast.svelte';
  import { PERMISSIONS, type PosSettings, type ProviderStatus } from '$lib/types';
  import AccountPanel from '$lib/components/AccountPanel.svelte';
  import BusinessSection from '$lib/components/pos/settings/BusinessSection.svelte';
  import MercadoPagoSection from '$lib/components/pos/settings/MercadoPagoSection.svelte';
  import MethodsSection from '$lib/components/pos/settings/MethodsSection.svelte';
  import PrinterSection from '$lib/components/pos/settings/PrinterSection.svelte';
  import RulesSection from '$lib/components/pos/settings/RulesSection.svelte';
  import TicketSection from '$lib/components/pos/settings/TicketSection.svelte';
  import Icon, { type IconName } from '$lib/components/ui/Icon.svelte';
  import LoadingRows from '$lib/components/ui/LoadingRows.svelte';
  import InstallPrompt from '$lib/components/pwa/InstallPrompt.svelte';
  import Appearance from './Appearance.svelte';
  import ClinicSettings from './ClinicSettings.svelte';
  import AgendaSettings from './AgendaSettings.svelte';
  import ServiceDurations from './ServiceDurations.svelte';
  import ComplianceSection from './ComplianceSection.svelte';
  import GrowthReferencesSettings from './GrowthReferencesSettings.svelte';
    import CalendarFeed from './CalendarFeed.svelte';
  import OnlineHub from './OnlineHub.svelte';
  import SecuritySettings from './SecuritySettings.svelte';

  interface Item {
    id: string;
    label: string;
    desc: string;
    icon: IconName;
    /** opens another page instead of a section here */
    to?: string;
    show: () => boolean;
  }
  interface Group {
    title: string;
    items: Item[];
  }

  const unlocked = () => !session.locked;
  const admin = () => unlocked() && session.has(PERMISSIONS.adminUsers);
  // las curvas de crecimiento se usan en Pediatría y en Nutrición (menores de 18 años)
  $effect(() => {
    if (session.status === 'authenticated') void session.loadClinic();
  });
  const growthGiro = () => [session.clinic?.kind, ...(session.clinic?.specialties ?? [])].some((k) => k === 'PEDIATRICS' || k === 'NUTRITION');
  const cobros = () => unlocked() && session.cobros && session.has(PERMISSIONS.posManage);

  const LAST_GROUP = 'Mi cuenta y esta app';
  // Grouped by what the person is looking for, not by who built it
  const GROUPS: Group[] = [
    {
      title: 'Mi consultorio',
      items: [
        { id: 'negocio', label: 'Datos del consultorio', desc: 'Nombre, teléfono, dirección, giro, especialidades y horario de atención', icon: 'building', show: admin },
        { id: 'equipo', to: '/equipo', label: 'Equipo', desc: 'Agregar personal, qué puede ver y hacer cada quien', icon: 'users', show: admin },
        { id: 'sucursales', to: '/organizacion', label: 'Sucursales', desc: 'Varias clínicas bajo la misma cuenta, con sus reportes juntos', icon: 'building', show: () => admin() && session.branches },
        { id: 'plan', to: '/suscripcion', label: 'Suscripción y plan', desc: 'Tu plan de Caresia, cuánto pagas y tus facturas', icon: 'sparkles', show: () => session.has(PERMISSIONS.adminUsers) }
      ]
    },
    {
      title: 'Citas y pacientes',
      items: [
        { id: 'agenda', label: 'Agenda', desc: 'Horario de cada profesional, salas, duración de los servicios y recordatorios por correo', icon: 'calendar', show: admin },
        { id: 'enlinea', label: 'Reservas y página pública', desc: 'Tu dirección en línea, reservas, página del consultorio, directorio de Caresia, portal del paciente y opiniones', icon: 'heart', show: admin },
        { id: 'medicamentos', to: '/recetas/medicamentos', label: 'Medicamentos de la clínica', desc: 'Tu lista de medicamentos para hacer recetas más rápido', icon: 'stethoscope', show: () => unlocked() && session.has(PERMISSIONS.adminHistorials) },
        { id: 'crecimiento', label: 'Tablas de crecimiento', desc: 'Curvas de peso y talla de niños (tablas de la OMS y el CDC, ya incluidas; carga las tuyas solo para actualizarlas)', icon: 'baby', show: () => admin() && growthGiro() }
      ]
    },
    {
      title: 'Cobros y facturación',
      items: [
        { id: 'ticket', label: 'Datos fiscales y ticket', desc: 'RFC, domicilio fiscal y lo que dice tu ticket de venta', icon: 'receipt', show: cobros },
        { id: 'ventas', label: 'Ventas y pagos', desc: 'IVA, descuentos y formas de pago (efectivo, tarjeta, transferencia)', icon: 'cash', show: cobros },
        { id: 'terminal', label: 'Cobro con tarjeta (Mercado Pago)', desc: 'Conecta tu cuenta de Mercado Pago y tu terminal Point', icon: 'wallet', show: cobros },
        { id: 'comisiones', to: '/pos/comisiones', label: 'Comisiones', desc: 'Cuánto gana cada profesional por sus servicios y ventas', icon: 'users', show: () => admin() && session.cobros },
        { id: 'impresora', label: 'Impresora de tickets', desc: 'Elegir la impresora: térmica USB, Bluetooth o la de tu computadora', icon: 'receipt', show: cobros }
      ]
    },
    {
      title: 'Seguridad y legal',
      items: [
        { id: 'seguridad', label: 'Seguridad', desc: 'Código extra al iniciar sesión (verificación en dos pasos) para el equipo', icon: 'lock', show: admin },
        { id: 'arco', to: '/arco-solicitudes', label: 'Solicitudes ARCO (bandeja)', desc: 'Lo que llega del formulario público. Cada solicitud también queda en el expediente del paciente', icon: 'shield', show: admin },
        { id: 'cumplimiento', label: 'Aviso de privacidad y datos legales', desc: 'Responsable sanitario, aviso de privacidad, derechos ARCO y pendientes de cumplimiento', icon: 'shield', show: admin }
      ]
    },
    {
      title: LAST_GROUP,
      items: [
        { id: 'cuenta', label: 'Mi cuenta', desc: 'Tu nombre, correo, cédula y cambio de contraseña', icon: 'user', show: () => true },
        { id: 'apariencia', label: 'Apariencia', desc: 'Tema claro u oscuro e instalar la app en tu dispositivo', icon: 'sun', show: () => true }
      ]
    }
  ];

  const groups = $derived(GROUPS.map((g) => ({ ...g, items: g.items.filter((i) => i.show()) })).filter((g) => g.items.length));
  const sections = $derived(groups.flatMap((g) => g.items).filter((i) => !i.to));
  // Enlaces viejos: «perfil» ahora vive en «Reservas y página pública»
  const requested = $derived.by(() => {
    const r = page.url.searchParams.get('s') ?? '';
    return r === 'perfil' ? 'enlinea' : r;
  });

  // Wide screens always show one section; on a phone the list comes first.
  let wide = $state(true);
  $effect(() => {
    const mq = window.matchMedia('(min-width: 768px)');
    wide = mq.matches;
    const on = (e: MediaQueryListEvent) => (wide = e.matches);
    mq.addEventListener('change', on);
    return () => mq.removeEventListener('change', on);
  });

  const section = $derived.by(() => {
    const hit = sections.find((i) => i.id === requested);
    if (hit) return hit;
    return wide ? (sections[0] ?? null) : null;
  });
  const open = (id: string) => goto(`/ajustes?s=${id}`, { noScroll: false, keepFocus: true });
  const back = () => goto('/ajustes', { keepFocus: true });

  // ---- cobros settings: loaded once, saved with one bar for every cobros section ----
  const POS_SECTIONS = ['ticket', 'ventas', 'terminal', 'impresora'];
  let s = $state<PosSettings | null>(null);
  let providers = $state<ProviderStatus | null>(null);
  let saved = $state('');
  let loadError = $state('');
  let started = false;
  const saveOp = new Op();

  const plain = (v: PosSettings) => JSON.stringify($state.snapshot(v));
  const dirty = $derived(!!s && plain(s) !== saved);

  async function loadPos() {
    loadError = '';
    try {
      const r = await api.pos.settings();
      s = r.settings;
      providers = r.providers;
      saved = plain(r.settings);
    } catch (e) {
      loadError = e instanceof Error ? e.message : 'No se pudieron cargar los ajustes.';
    }
  }
  async function refreshProviders() {
    try {
      providers = (await api.pos.settings()).providers;
    } catch {
      /* keep the last known status */
    }
  }
  $effect(() => {
    if (section && POS_SECTIONS.includes(section.id) && !started) {
      started = true;
      untrack(() => void loadPos());
    }
  });

  // Which sections hold unsaved changes (the dot in the list)
  const KEYS: Record<string, (keyof PosSettings)[]> = {
    ticket: ['business_name', 'legal_name', 'rfc', 'tax_regime', 'tax_address', 'zip_code', 'phone', 'ticket_header', 'ticket_footer', 'show_tax_line'],
    ventas: ['currency', 'default_tax_rate', 'allow_negative_stock', 'require_open_cash', 'allow_discounts', 'max_discount_pct', 'methods'],
    impresora: ['printer']
  };
  function dirtyIn(id: string): boolean {
    if (!s || !saved || !KEYS[id]) return false;
    const base = JSON.parse(saved) as PosSettings;
    return KEYS[id].some((k) => JSON.stringify(s![k]) !== JSON.stringify(base[k]));
  }

  function validate(v: PosSettings): string {
    if (!v.methods.length) return 'Activa al menos un método de pago.';
    if (v.zip_code && !/^\d{5}$/.test(v.zip_code.trim())) return 'El código postal debe tener 5 dígitos.';
    return '';
  }
  async function save() {
    if (!s) return;
    const bad = validate(s);
    if (bad) return saveOp.fail(bad);
    const body = { ...($state.snapshot(s) as PosSettings), rfc: s.rfc.trim().toUpperCase() };
    let out: PosSettings | null = null;
    if (await saveOp.run(async () => (out = await api.pos.saveSettings(body)))) {
      s = out;
      saved = plain(out!);
      toast.show('Ajustes guardados');
    }
  }
  function discard() {
    if (saved) s = JSON.parse(saved);
    saveOp.reset();
  }

  // Back from Mercado Pago's authorization screen
  $effect(() => {
    const mp = page.url.searchParams.get('mp');
    if (!mp) return;
    const reason = page.url.searchParams.get('reason') ?? '';
    const detail = page.url.searchParams.get('detail') ?? '';
    untrack(() => {
      if (mp === 'ok') toast.show('Cuenta de Mercado Pago conectada');
      else {
        const why: Record<string, string> = {
          cancelled: 'Cancelaste la autorización en Mercado Pago.',
          state: 'El enlace de conexión caducó. Inténtalo de nuevo.',
          oauth_failed: `Mercado Pago no aceptó la conexión${detail ? `: ${detail}` : ''}. Revisa que la URL de redireccionamiento de tu aplicación sea exactamente la que usa este servidor.`
        };
        toast.show(why[reason] ?? 'No se pudo conectar Mercado Pago. Inténtalo de nuevo.', 'error', 9000);
      }
      void goto('/ajustes?s=terminal', { replaceState: true, noScroll: true, keepFocus: true });
      if (started) void refreshProviders();
    });
  });

  async function logout() {
    await session.logout();
    await goto('/', { replaceState: true });
  }
</script>

<div class="grid gap-6 md:gap-10 md:grid-cols-[15rem_minmax(0,1fr)] md:items-start {dirty ? 'pb-24' : ''}">
  <!-- Categories: same language as the sidebar -->
  <nav class="grid min-w-0 grid-cols-[minmax(0,1fr)] gap-5 {section && !wide ? 'hidden' : ''}" aria-label="Secciones de ajustes">
    <header>
      <h1 class="display text-[1.875rem] leading-[1.1] sm:text-4xl">Ajustes</h1>
      <p class="mt-1.5 text-[15px] text-app-muted md:hidden">Tu consultorio, tus citas, tus cobros y tu cuenta.</p>
    </header>

    <div class="grid min-w-0 gap-6">
      {#each groups as g (g.title)}
        <div class="min-w-0">
          <p class="section-title pb-2 md:pl-3">{g.title}</p>
          <ul class="min-w-0 max-md:divide-y max-md:divide-app-ink/12 max-md:border-y max-md:border-app-ink/14">
            {#each g.items as item (item.id)}
              {@const on = !item.to && section?.id === item.id}
              <li>
                {#if item.to}
                  <a href={item.to} class="flex w-full min-w-0 items-center gap-3 overflow-hidden rounded-xl py-3 text-app-muted transition-colors hover:text-app-ink md:min-h-10 md:px-3 md:py-1.5 md:hover:bg-app-ink/5">
                    <Icon name={item.icon} size={19} class="flex-none" />
                    <span class="min-w-0 flex-1">
                      <span class="block text-[15px] font-medium">{item.label}</span>
                      <small class="block text-[13px] font-normal md:hidden">{item.desc}</small>
                    </span>
                    <Icon name="chevron-down" size={16} class="-rotate-90 flex-none opacity-60 md:hidden" />
                  </a>
                {:else}
                  <button
                    type="button"
                    class="flex w-full min-w-0 items-center gap-3 overflow-hidden rounded-xl py-3 text-left transition-colors md:min-h-10 md:px-3 md:py-1.5 {on ? 'text-app-ink md:bg-app-surface md:ring-1 md:ring-inset md:ring-app-ink/14' : 'text-app-muted hover:text-app-ink md:hover:bg-app-ink/5'}"
                    aria-current={on ? 'page' : undefined}
                    onclick={() => open(item.id)}
                  >
                    <Icon name={item.icon} size={19} class="flex-none" />
                    <span class="min-w-0 flex-1">
                      <span class="flex min-w-0 items-center gap-1.5 text-[15px] font-medium">
                        <span class="truncate">{item.label}</span>{#if dirtyIn(item.id)}<i class="h-2 w-2 flex-none rounded-full bg-app-warning" aria-label="Con cambios sin guardar"></i>{/if}
                      </span>
                      <small class="block text-[13px] font-normal md:hidden">{item.desc}</small>
                    </span>
                    <Icon name="chevron-down" size={16} class="-rotate-90 flex-none opacity-60 md:hidden" />
                  </button>
                {/if}
              </li>
            {/each}
            {#if g.title === LAST_GROUP}
              <li>
                <button type="button" class="flex w-full items-center gap-3 rounded-xl py-3 text-left text-app-muted transition-colors hover:text-app-danger md:min-h-10 md:px-3 md:py-1.5" onclick={logout}>
                  <Icon name="logout" size={20} class="flex-none" />
                  <span class="min-w-0 flex-1">
                    <span class="block truncate text-[15px] font-medium">Cerrar sesión</span>
                    <small class="block truncate text-[13px] font-normal md:hidden">{session.user?.username ? `Sales como ${session.user.username}` : 'Salir de este dispositivo'}</small>
                  </span>
                </button>
              </li>
            {/if}
          </ul>
        </div>
      {/each}
    </div>
  </nav>

  <!-- Section -->
  {#if section}
    <main class="min-w-0">
      <header class="mb-5 flex items-start gap-3">
        {#if !wide}
          <button type="button" class="icon-btn mt-1" aria-label="Volver a Ajustes" onclick={back}><Icon name="arrow-left" size={20} /></button>
        {/if}
        <div class="min-w-0">
          <h2 class="display text-[1.75rem] leading-[1.1] sm:text-[2rem]">{section.label}</h2>
          <p class="mt-1.5 text-[15px] text-app-muted">{section.desc}</p>
        </div>
      </header>

      {#if section.id === 'negocio'}
        <ClinicSettings />
      {:else if section.id === 'agenda'}
        <div class="grid gap-10">
          <AgendaSettings part="agenda" />
          <ServiceDurations />
        </div>
      {:else if section.id === 'enlinea'}
        <OnlineHub />
      {:else if section.id === 'crecimiento'}
        <GrowthReferencesSettings />
      {:else if section.id === 'seguridad'}
        <SecuritySettings />
      {:else if section.id === 'cumplimiento'}
        <ComplianceSection />
      {:else if section.id === 'apariencia'}
        <Appearance />
        <InstallPrompt />
      {:else if section.id === 'cuenta'}
        <AccountPanel embedded />
        <CalendarFeed />
      {:else if loadError}
        <Alert>{loadError} <button type="button" class="ml-2 underline" onclick={loadPos}>Reintentar</button></Alert>
      {:else if !s || !providers}
        <div><LoadingRows /></div>
      {:else}
        <div class="grid gap-8">
          {#if section.id === 'ticket'}
            <BusinessSection bind:s />
            <TicketSection bind:s />
          {:else if section.id === 'ventas'}
            <RulesSection bind:s />
            <MethodsSection bind:s {providers} />
          {:else if section.id === 'terminal'}
            <MercadoPagoSection {providers} onchanged={refreshProviders} />
          {:else if section.id === 'impresora'}
            <PrinterSection bind:s />
          {/if}
        </div>
      {/if}
    </main>
  {:else if !wide}
    <!-- nothing: the list above is the page -->
  {:else}
    <div class="card"><p class="p-6 text-sm text-app-muted">No tienes ajustes disponibles con tu rol.</p></div>
  {/if}
</div>

{#if dirty || saveOp.phase === 'error'}
  <div class="fixed inset-x-0 bottom-0 z-40 border-t border-app-ink/14 bg-app-panel px-4 py-3 sm:px-6 lg:left-64 lg:px-10" role="region" aria-label="Cambios sin guardar">
    <div class="flex max-w-[75rem] flex-wrap items-center justify-between gap-3">
      <p class="text-sm {saveOp.phase === 'error' ? 'font-medium text-app-danger' : 'text-app-muted'}" role={saveOp.phase === 'error' ? 'alert' : undefined}>
        {saveOp.phase === 'error' ? saveOp.message : 'Tienes cambios sin guardar.'}
      </p>
      <div class="flex gap-2">
        <button type="button" class="btn-secondary" disabled={saveOp.phase === 'loading'} onclick={discard}>Descartar</button>
        <button type="button" class="btn-primary" disabled={saveOp.phase === 'loading'} onclick={save}>
          {#if saveOp.phase === 'loading'}<span class="spin"></span>{/if}Guardar cambios
        </button>
      </div>
    </div>
  </div>
{/if}
