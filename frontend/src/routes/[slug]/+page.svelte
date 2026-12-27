<script lang="ts">
  import { page } from '$app/state';
  import { onMount } from 'svelte';
  import { profileApi, type PublicClinic } from '$lib/api/profile';
  import TeamPolaroids from '$lib/components/clinic/TeamPolaroids.svelte';
  import PhotoCarousel from '$lib/components/clinic/PhotoCarousel.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';
  import Stars from '$lib/components/ui/Stars.svelte';
  import InsurerBadge from '$lib/components/ui/InsurerBadge.svelte';
  import { dateShort, moneyCents } from '$lib/format';
  import { theme } from '$lib/theme.svelte';
  import { LAMINA_GIRO } from '$lib/laminas';
  import { CLINIC_KINDS, type ClinicKind } from '$lib/types';

  const slug = $derived(page.params.slug ?? '');
  let c = $state<PublicClinic | null>(null);
  let view = $state<'loading' | 'ready' | 'invalid'>('loading');

  $effect(() => theme.init());
  onMount(async () => {
    try {
      c = await profileApi.publicClinic(slug);
      view = 'ready';
    } catch {
      view = 'invalid';
    }
  });

  const featured = $derived((c?.services ?? []).filter((s) => s.featured).slice(0, 4));
  const showInsurance = $derived(!!c?.accepts_insurance && (c?.insurances.length ?? 0) > 0);
  const wa = $derived(c?.whatsapp ? `https://wa.me/${c.whatsapp.replace(/\D/g, '')}` : '');
  const mapsHref = $derived(c?.maps_url || (c?.address ? `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(c.address)}` : ''));
  const giros = $derived((c?.kinds ?? []).map((k) => CLINIC_KINDS[k as ClinicKind]).filter(Boolean));
  const lamina = $derived(LAMINA_GIRO[c?.kinds?.[0] as ClinicKind] ?? LAMINA_GIRO.GENERAL_MEDICAL);
  const place = $derived([c?.neighborhood, c?.city, c?.state].filter(Boolean).join(', '));
  const credentialed = $derived((c?.professionals ?? []).filter((p) => p.cedula || p.bio));
  const SEP = 'https://www.cedulaprofesional.sep.gob.mx/';
  const initials = (n: string) => n.split(/\s+/).filter(Boolean).slice(0, 2).map((w) => w[0]?.toUpperCase()).join('');
  const btn = 'inline-flex whitespace-nowrap h-12 items-center justify-center gap-2 rounded-lg px-6 text-[15px] font-semibold transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-signal focus-visible:ring-offset-2';
</script>

<svelte:head>
  <title>{c ? `${c.name} · ${c.tagline || 'Consultorio'}` : 'Consultorio'}</title>
  {#if view === 'invalid' || (view !== 'loading' && !c)}<meta name="robots" content="noindex" />{/if}
  {#if c}
    <meta name="description" content={c.tagline || `Agenda tu cita en ${c.name}`} />
    <meta property="og:title" content={c.name} />
    {#if c.cover_url}<meta property="og:image" content={c.cover_url} />{/if}
  {/if}
</svelte:head>

<div class="landing grabado min-h-screen overflow-x-clip bg-paper font-body text-ink antialiased" data-theme={theme.mode}>
  {#if view === 'loading'}
    <div class="mx-auto max-w-5xl px-5 py-16"><div class="h-64 animate-pulse rounded-xl bg-ink/5"></div></div>
  {:else if view === 'invalid' || !c}
    <div class="mx-auto grid min-h-screen max-w-md place-items-center px-5 text-center">
      <div>
        <h1 class="font-display text-4xl">Página no disponible</h1>
        <p class="mt-3 text-ink-soft">Este consultorio no tiene una página pública activa.</p>
        <a href="/" class="{btn} mt-6 bg-ink text-paper hover:bg-signal">Ir a Caresia</a>
      </div>
    </div>
  {:else}
    <!-- top bar -->
    <header class="sticky top-0 z-30 border-b border-ink/10 bg-paper">
      <div class="mx-auto flex h-16 max-w-6xl items-center gap-4 px-5 sm:px-8">
        <a href="#inicio" class="flex min-w-0 items-center gap-3">
          {#if c.profile_url}<img src={c.profile_url} alt="" class="h-9 w-9 flex-none rounded-xl object-cover" />{:else}<span class="grid h-9 w-9 flex-none place-items-center rounded-xl bg-ink text-paper"><Icon name="plus" size={18} stroke={2.6} /></span>{/if}
          <span class="truncate font-display text-xl">{c.name}</span>
        </a>
        <nav class="ml-auto hidden items-center gap-6 text-sm text-ink-soft md:flex" aria-label="Secciones">
          {#if giros.length}<a href="#servicios" class="hover:text-ink">Especialidades</a>{/if}
          {#if featured.length}<a href="#destacados" class="hover:text-ink">Empieza aquí</a>{/if}
          {#if c.services.length}<a href="#precios" class="hover:text-ink">Precios</a>{/if}
          {#if showInsurance}<a href="#seguros" class="hover:text-ink">Seguros</a>{/if}
          {#if c.faqs?.length}<a href="#preguntas" class="hover:text-ink">Preguntas</a>{/if}
          {#if c.reviews?.length}<a href="#opiniones" class="hover:text-ink">Opiniones</a>{/if}
          {#if c.professionals.length}<a href="#equipo" class="hover:text-ink">Equipo</a>{/if}
          {#if c.address || c.phone || c.email || wa || c.hours_text || c.website}<a href="#contacto" class="hover:text-ink">Contacto</a>{/if}
        </nav>
        {#if c.booking_url}<a href={c.booking_url} class="{btn} ml-auto h-10 bg-ink px-5 text-sm text-paper hover:bg-signal md:ml-0">Agendar cita</a>{/if}
      </div>
    </header>

    <!-- cover, profile and name -->
    <section id="inicio" class="mx-auto max-w-6xl px-5 pt-6 sm:px-8">
      <div class="relative overflow-hidden rounded-xl bg-ink">
        {#if c.cover_url}
          <img src={c.cover_url} alt="" class="aspect-[2/1] w-full object-cover sm:aspect-[3/1]" />
          
        {:else}
          <div class="relative aspect-[2/1] w-full overflow-hidden bg-[#0B2540] sm:aspect-[3/1]" aria-hidden="true">
            <img src="/laminas/{lamina.n}.webp" alt="" width={lamina.w} height={lamina.h} class="absolute right-[6%] top-1/2 h-[125%] w-auto -translate-y-1/2 opacity-90 [filter:brightness(0)_invert(1)]" />
          </div>
        {/if}
      </div>
      <div class="relative -mt-14 flex flex-col gap-5 px-4 sm:-mt-16 sm:flex-row sm:items-start sm:gap-6 sm:px-8">
        <div class="h-28 w-28 flex-none overflow-hidden rounded-xl bg-panel p-1 ring-1 ring-ink/10 sm:h-32 sm:w-32">
          {#if c.profile_url}<img src={c.profile_url} alt="Logo de {c.name}" class="h-full w-full rounded-xl object-cover" />{:else}<span class="grid h-full w-full place-items-center rounded-xl bg-ink text-paper"><Icon name="plus" size={44} stroke={2.4} /></span>{/if}
        </div>
        <div class="min-w-0 pb-1 sm:mt-[4.5rem]">
          <h1 class="font-display text-[clamp(2.4rem,6vw,4rem)] leading-[0.98] tracking-[-0.02em]">{c.name}</h1>
          {#if c.tagline}<p class="mt-2 max-w-2xl text-lg text-ink-soft">{c.tagline}</p>{/if}
          {#if place}<p class="mt-2 flex items-center gap-1.5 text-[15px] text-ink-soft"><Icon name="building" size={16} />{place}</p>{/if}
          {#if c.rating && c.rating.count > 0}
            <p class="mt-3 flex items-center gap-2 text-sm"><Stars value={c.rating.average} size={18} /><strong>{c.rating.average.toFixed(1)}</strong><span class="text-ink-soft">({c.rating.count} {c.rating.count === 1 ? 'opinión' : 'opiniones'})</span></p>
          {/if}
        </div>
      </div>
      <div class="mt-6 flex flex-wrap gap-3">
        {#if c.booking_url}<a href={c.booking_url} class="{btn} bg-signal text-paper hover:bg-ink"><Icon name="calendar" size={18} />Agendar cita</a>{/if}
        {#if c.phone}<a href="tel:{c.phone.replace(/[^\d+]/g, '')}" class="{btn} bg-panel text-ink ring-1 ring-ink/15 hover:bg-ink hover:text-paper"><Icon name="phone" size={18} />Llamar</a>{/if}
        {#if wa}<a href={wa} target="_blank" rel="noopener noreferrer" class="{btn} bg-panel text-ink ring-1 ring-ink/15 hover:bg-ink hover:text-paper"><Icon name="chat" size={18} />WhatsApp</a>{/if}
        {#if mapsHref}<a href={mapsHref} target="_blank" rel="noopener noreferrer" class="{btn} bg-panel text-ink ring-1 ring-ink/15 hover:bg-ink hover:text-paper"><Icon name="building" size={18} />Cómo llegar</a>{/if}
      </div>
    </section>

    {#if c.gallery.length}
      <section class="mx-auto mt-12 max-w-6xl px-5 sm:px-8" aria-label="Galería"><PhotoCarousel photos={c.gallery} label="Fotos de {c.name}" /></section>
    {/if}

    {#if c.about || c.highlights?.length}
      <section class="mx-auto mt-20 max-w-6xl px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Conócenos</h2>
        {#if c.about}<p class="mt-6 max-w-3xl whitespace-pre-line text-lg leading-relaxed text-ink-soft">{c.about}</p>{/if}
        {#if c.highlights?.length}
          <ul class="mt-8 grid max-w-4xl gap-3 sm:grid-cols-2" aria-label="Por qué elegirnos">
            {#each c.highlights as h (h)}
              <li class="flex items-start gap-3 text-[17px]"><Icon name="check" size={20} class="mt-1 flex-none text-signal" /><span>{h}</span></li>
            {/each}
          </ul>
        {/if}
      </section>
    {/if}

    {#if featured.length}
      <section id="destacados" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Empieza por aquí</h2>
        <p class="mt-4 max-w-2xl text-lg text-ink-soft">Si no sabes por dónde comenzar, estas son las mejores puertas de entrada.</p>
        <ul class="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {#each featured as sv (sv.id)}
            <li class="flex flex-col rounded-xl bg-panel p-6 ring-1 ring-ink/10">
              <div class="flex items-start justify-between gap-3">
                <h3 class="font-display text-2xl leading-tight">{sv.name}</h3>
                {#if sv.price_cents > 0}<span class="whitespace-nowrap text-sm font-semibold tabular-nums text-signal">{moneyCents(sv.price_cents)}</span>{/if}
              </div>
              {#if sv.description}<p class="mt-3 flex-1 text-[15px] leading-relaxed text-ink-soft">{sv.description}</p>{:else}<span class="flex-1"></span>{/if}
              {#if c.booking_url && !sv.package_sessions}<a href="{c.booking_url}?servicio={sv.id}" class="mt-5 inline-flex items-center gap-1.5 text-[15px] font-medium text-signal hover:underline">Reservar este servicio <Icon name="arrow-right" size={16} /></a>
              {:else if wa}<a href={wa} target="_blank" rel="noopener noreferrer" class="mt-5 inline-flex items-center gap-1.5 text-[15px] font-medium text-signal hover:underline">Preguntar por WhatsApp <Icon name="arrow-right" size={16} /></a>{/if}
            </li>
          {/each}
        </ul>
      </section>
    {/if}

    {#if giros.length}
      <section id="servicios" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Lo que atendemos</h2>
        <ul class="mt-6 grid border-t border-ink/15 sm:grid-cols-2 sm:gap-x-12 lg:grid-cols-3">
          {#each giros as g (g.label)}
            <li class="flex items-start gap-4 border-b border-ink/15 py-5">
              <Icon name={g.icon} size={28} class="flex-none text-signal" />
              <span>
                <span class="block font-display text-2xl leading-tight">{g.label}</span>
                <span class="mt-1 block text-[15px] text-ink-soft">{g.hint}</span>
              </span>
            </li>
          {/each}
        </ul>
      </section>
    {/if}

    {#if c.services.length}
      <section id="precios" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Servicios y precios</h2>
        <ul class="mt-6 divide-y divide-ink/15 border-y border-ink/15">
          {#each c.services as sv (sv.id)}
            <li class="flex flex-wrap items-center justify-between gap-x-4 gap-y-2 py-4">
              <span class="min-w-0">
                <span class="block text-[17px] font-medium">{sv.name}</span>
                <span class="flex flex-wrap items-center gap-x-2 gap-y-1 text-sm text-ink-faint">
                  {#if sv.package_sessions}<span class="rounded-md bg-signal-soft px-2 py-0.5 text-xs font-medium text-signal">Paquete de {sv.package_sessions} sesiones</span>{/if}
                  {#if sv.duration_minutes}<span>{sv.duration_minutes} min</span>{/if}
                  {#if sv.modality !== 'presencial'}<span class="inline-flex items-center gap-1 rounded-md bg-signal-soft px-2 py-0.5 text-xs font-medium text-signal"><Icon name="video" size={12} />{sv.modality === 'videollamada' ? 'Por videollamada' : 'En persona o videollamada'}</span>{/if}
                </span>
              </span>
              <span class="flex items-center gap-4">
                <span class="whitespace-nowrap text-xl font-semibold tabular-nums">{sv.price_cents > 0 ? moneyCents(sv.price_cents) : 'Consultar'}</span>
                {#if c.booking_url && !sv.package_sessions}<a href="{c.booking_url}?servicio={sv.id}" class="rounded-lg bg-ink px-4 py-2 text-sm font-medium text-paper transition hover:bg-signal">Reservar</a>{/if}
              </span>
            </li>
          {/each}
        </ul>
        <p class="mt-3 text-xs text-ink-faint">Precios de referencia; el consultorio confirma el costo final según tu caso.</p>
      </section>
    {/if}

    {#if c.professionals.length}
      <section id="equipo" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Nuestro equipo</h2>
        <div class="mt-10"><TeamPolaroids people={c.professionals} /></div>
        {#if credentialed.length}
          <ul class="mt-10 grid gap-4 md:grid-cols-2">
            {#each credentialed as p (p.name)}
              <li class="rounded-xl bg-panel p-6 ring-1 ring-ink/10">
                <p class="font-display text-2xl leading-tight">{p.name}</p>
                {#if p.title}<p class="text-[15px] text-ink-soft">{p.title}</p>{/if}
                {#if p.cedula}
                  <p class="mt-3 flex flex-wrap items-center gap-x-2 gap-y-1 text-sm">
                    <span class="inline-flex items-center gap-1.5 rounded-md bg-signal-soft px-2.5 py-1 font-medium text-signal"><Icon name="check" size={14} />Cédula profesional {p.cedula}</span>
                    {#if p.cedula_specialty}<span class="text-ink-faint">· {p.cedula_specialty}</span>{/if}
                    <a class="text-signal underline" href={SEP} target="_blank" rel="noopener noreferrer">Verificar en la SEP</a>
                  </p>
                {/if}
                {#if p.bio}<p class="mt-3 whitespace-pre-line text-[15px] leading-relaxed text-ink-soft">{p.bio}</p>{/if}
              </li>
            {/each}
          </ul>
        {/if}
      </section>
    {/if}

    {#if c.rating && c.rating.count > 0}
      <section id="opiniones" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Lo que dicen nuestros pacientes</h2>
        <p class="mt-3 flex items-center gap-2 text-sm text-ink-soft"><Icon name="check" size={16} />Opiniones verificadas: solo las pueden dejar pacientes que tuvieron su cita.</p>
        {#if c.reviews?.length}
          <ul class="mt-8 grid gap-4 md:grid-cols-2">
            {#each c.reviews as r}
              <li class="rounded-xl bg-panel p-6 ring-1 ring-ink/10">
                <Stars value={r.rating} size={16} /><p class="mt-3 text-[17px] leading-relaxed">«{r.comment}»</p>
                <p class="mt-3 text-xs text-ink-faint">{dateShort(r.date + 'T12:00:00')}{r.verified ? ' · Paciente verificado' : ''}</p>
                {#if r.reply}<div class="mt-4 rounded-lg bg-ink/[0.04] p-4"><p class="text-[13px] font-medium text-ink-faint">Respuesta de {c.name}</p><p class="mt-1 text-[15px] text-ink-soft">{r.reply}</p></div>{/if}
              </li>
            {/each}
          </ul>
        {/if}
        {#if c.review_url}<a class="{btn} mt-6 bg-panel text-ink ring-1 ring-ink/15 hover:bg-ink hover:text-paper" href={c.review_url} target="_blank" rel="noopener noreferrer">Déjanos tu reseña en Google</a>{/if}
      </section>
    {/if}

    {#if showInsurance}
      <section id="seguros" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Aceptamos seguros</h2>
        <p class="mt-4 max-w-2xl text-lg text-ink-soft">Estas son las aseguradoras con las que trabajamos. Si tienes dudas sobre tu cobertura, escríbenos antes de tu cita.</p>
        <ul class="mt-8 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {#each c.insurances as ins (ins)}
            <li class="rounded-lg bg-panel p-3.5 ring-1 ring-ink/10"><InsurerBadge name={ins} /></li>
          {/each}
        </ul>
      </section>
    {/if}

    {#if c.faqs?.length}
      <section id="preguntas" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
        <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Preguntas frecuentes</h2>
        <div class="mt-6 max-w-3xl divide-y divide-ink/15 border-y border-ink/15">
          {#each c.faqs as f (f.q)}
            <details class="group">
              <summary class="flex cursor-pointer list-none items-center justify-between gap-4 py-4 text-[17px] font-medium [&::-webkit-details-marker]:hidden">
                {f.q}<Icon name="chevron-down" size={18} class="flex-none text-signal transition-transform group-open:rotate-180" />
              </summary>
              <p class="whitespace-pre-line pb-5 text-[16px] leading-relaxed text-ink-soft">{f.a}</p>
            </details>
          {/each}
        </div>
        {#if wa}<a href={wa} target="_blank" rel="noopener noreferrer" class="{btn} mt-6 bg-panel text-ink ring-1 ring-ink/15 hover:bg-ink hover:text-paper"><Icon name="whatsapp" size={18} />Preguntar por WhatsApp</a>{/if}
      </section>
    {/if}

    <!-- contact -->
    {#if c.address || c.phone || c.email || wa || c.hours_text || c.website || c.instagram_url || c.facebook_url || c.payment_methods.length}
    <section id="contacto" class="mx-auto mt-20 max-w-6xl scroll-mt-24 px-5 sm:px-8">
      <h2 class="font-display text-[clamp(2rem,4.5vw,3.2rem)] leading-[1]">Visítanos</h2>
      <dl class="mt-6 grid gap-x-12 gap-y-6 border-t border-ink/15 pt-6 sm:grid-cols-2 lg:grid-cols-3">
        {#if c.address}<div><dt class="text-[13px] font-medium text-ink-faint">Dirección</dt><dd class="mt-1">{c.address}{#if mapsHref}<br /><a class="text-signal underline" href={mapsHref} target="_blank" rel="noopener noreferrer">Ver en Google Maps</a>{/if}</dd></div>{/if}
        {#if c.phone}<div><dt class="text-[13px] font-medium text-ink-faint">Teléfono</dt><dd class="mt-1"><a class="hover:text-signal" href="tel:{c.phone.replace(/[^\d+]/g, '')}">{c.phone}</a></dd></div>{/if}
        {#if c.email}<div><dt class="text-[13px] font-medium text-ink-faint">Correo</dt><dd class="mt-1 break-all"><a class="hover:text-signal" href="mailto:{c.email}">{c.email}</a></dd></div>{/if}
        {#if wa}<div><dt class="text-[13px] font-medium text-ink-faint">WhatsApp</dt><dd class="mt-1"><a class="hover:text-signal" href={wa} target="_blank" rel="noopener noreferrer">{c.whatsapp}</a></dd></div>{/if}
        {#if c.hours_text}<div><dt class="text-[13px] font-medium text-ink-faint">Horario</dt><dd class="mt-1 whitespace-pre-line">{c.hours_text}</dd></div>{/if}
        {#if c.payment_methods.length}<div><dt class="text-[13px] font-medium text-ink-faint">Formas de pago</dt><dd class="mt-1">{c.payment_methods.join(', ')}</dd></div>{/if}
        {#if c.languages.length}<div><dt class="text-[13px] font-medium text-ink-faint">Idiomas</dt><dd class="mt-1">{c.languages.join(', ')}</dd></div>{/if}
        {#if c.instagram_url || c.facebook_url}
          <div><dt class="text-[13px] font-medium text-ink-faint">Redes</dt>
            <dd class="mt-1 flex items-center gap-3">
              {#if c.instagram_url}<a href={c.instagram_url} target="_blank" rel="noopener noreferrer" aria-label="Instagram de {c.name}" class="grid h-10 w-10 place-items-center rounded-full bg-signal-soft text-signal transition hover:bg-signal hover:text-white"><Icon name="instagram" size={20} /></a>{/if}
              {#if c.facebook_url}<a href={c.facebook_url} target="_blank" rel="noopener noreferrer" aria-label="Facebook de {c.name}" class="grid h-10 w-10 place-items-center rounded-full bg-signal-soft text-signal transition hover:bg-signal hover:text-white"><Icon name="facebook" size={20} /></a>{/if}
            </dd></div>
        {/if}
        {#if c.website}<div><dt class="text-[13px] font-medium text-ink-faint">Sitio web</dt><dd class="mt-1 break-all"><a class="text-signal underline" href={c.website} target="_blank" rel="noopener noreferrer">{c.website.replace(/^https:\/\//, '')}</a></dd></div>{/if}
      </dl>
    </section>
    {/if}

    {#if c.booking_url}
      <section class="mx-auto mt-20 max-w-6xl px-5 sm:px-8" aria-labelledby="cta-h">
        <div class="overflow-hidden rounded-xl bg-[#0B2540] px-6 py-16 text-center text-white sm:py-20">
          <h2 id="cta-h" class="mx-auto max-w-3xl font-display text-[clamp(2.2rem,5vw,3.75rem)] leading-[1.05] tracking-[-0.02em]">¿Listo para tu cita?</h2>
          <p class="mx-auto mt-5 max-w-md text-[17px] text-white/80">Elige a tu especialista y el horario que mejor te acomode en {c.name}.</p>
          <div class="mt-10 flex flex-wrap items-center justify-center gap-4">
            <a href={c.booking_url} class="{btn} bg-white text-[#0B2540] hover:bg-[#D7E6F5]"><Icon name="calendar" size={18} />Agendar mi cita</a>
            {#if c.phone}<a href="tel:{c.phone.replace(/[^\d+]/g, '')}" class="px-4 py-2 text-[16px] font-medium text-white/90 underline decoration-white/40 underline-offset-4 hover:decoration-white">Prefiero llamar</a>{:else if wa}<a href={wa} target="_blank" rel="noopener noreferrer" class="px-4 py-2 text-[16px] font-medium text-white/90 underline decoration-white/40 underline-offset-4 hover:decoration-white">Prefiero escribir por WhatsApp</a>{/if}
          </div>
        </div>
      </section>
    {/if}

    {#if wa}
      <a href={wa} target="_blank" rel="noopener noreferrer" aria-label="Escribir por WhatsApp a {c.name}"
        class="fixed bottom-5 right-5 z-40 grid h-14 w-14 place-items-center rounded-full bg-[#25D366] text-white shadow-[0_14px_30px_-8px_rgba(0,0,0,0.45)] transition hover:scale-105 focus-visible:outline-none focus-visible:ring-4 focus-visible:ring-[#25D366]/40 sm:bottom-6 sm:right-6">
        <Icon name="whatsapp" size={28} stroke={1.9} />
      </a>
    {/if}

    <footer class="mx-auto mt-16 max-w-6xl px-5 pb-10 text-center text-xs text-ink-faint sm:px-8">
      {#if c.listed}<a href="/directorio" class="mb-3 inline-block font-medium text-ink-soft hover:text-signal">← Buscar más especialistas en el directorio de Caresia</a><br />{/if}
      © {new Date().getFullYear()} {c.name} · Página creada con <a href="/" class="font-medium text-ink-soft hover:text-signal">Caresia</a>
    </footer>
  {/if}
</div>
