<script lang="ts">
  import Icon from './Icon.svelte';
  import { plans, registerFor } from './data';
  import { btn } from './motion';

  const steps = [
    { title: 'Prueba Caresia gratis', text: 'Crea tu cuenta: empiezas en el plan Básico y cambias de plan cuando lo necesites.' },
    { title: 'Configura tu consultorio', text: 'En Crecimiento y Pro te acompañamos en el alta, tus usuarios y sus permisos.' },
    { title: 'Empieza a atender', text: 'Registra pacientes y citas desde el primer día.' }
  ];
</script>

<section id="precios" class="scroll-mt-20">
  <div class="mx-auto max-w-[1360px] px-5 py-16 sm:px-8 lg:py-28">
    <div class="grid gap-5 lg:grid-cols-[1.5fr_1fr] lg:items-end lg:gap-16">
      <h2 class="font-display text-[clamp(2.25rem,4.4vw,4rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">Planes claros, sin letras chiquitas.</h2>
      <p class="max-w-lg text-lg leading-relaxed text-ink-soft">Pago mensual, sin plazo forzoso. Cancela cuando quieras.</p>
    </div>
    <ul class="mt-12 grid overflow-hidden rounded-xl ring-1 ring-ink/20 lg:grid-cols-3">
      {#each plans as p}
        {@const dark = p.featured}
        <li class="flex flex-col p-7 sm:p-9 {dark ? 'l-deep bg-ink text-paper' : ''}">
          <div class="flex flex-wrap items-baseline justify-between gap-x-4">
            <h3 class="font-display text-3xl">{p.name}</h3>
            {#if dark}<span class="text-[15px] text-paper/80">Recomendado</span>{/if}
          </div>
          <p class="mt-1 text-[16px] {dark ? 'text-paper/75' : 'text-ink-soft'}">{p.tagline}</p>
          <p class="mt-7 font-display text-6xl leading-none tracking-[-0.03em] tabular-nums">{p.price}</p>
          <p class="mt-2 text-[15px] {dark ? 'text-paper/75' : 'text-ink-soft'}">{p.period} + IVA</p>
          <ul class="mt-7 flex-1 space-y-3 text-[16px] leading-snug">
            {#each p.highlights as f}
              <li class="flex gap-3"><Icon name="check" class="mt-0.5 h-4 w-4 flex-none {dark ? 'text-mint' : 'text-signal'}" strokeWidth={2.4} /><span>{f}</span></li>
            {/each}
          </ul>
          <details class="mt-6 text-[15px] {dark ? 'text-paper/80' : 'text-ink-soft'}">
            <summary class="cursor-pointer select-none py-1 font-medium underline decoration-current/30 underline-offset-4 hover:decoration-current">Ver todas las características</summary>
            <ul class="mt-3 space-y-2">
              {#if p.includes}<li class="font-semibold {dark ? 'text-paper' : 'text-ink'}">{p.includes}</li>{/if}
              {#each p.features as f}<li>{f}</li>{/each}
            </ul>
          </details>
          <a href={registerFor(p.id)} class="{btn} mt-7 h-14 px-6 text-[17px] {dark ? 'bg-paper text-ink hover:bg-signal-soft focus-visible:ring-offset-ink' : 'bg-ink text-paper hover:bg-signal'}">{p.cta}</a>
        </li>
      {/each}
    </ul>
    <p class="mt-5 text-[15px] text-ink-soft">Precios en pesos mexicanos · IVA no incluido</p>

    <ol class="mt-16 grid gap-8 md:grid-cols-3 md:gap-12">
      {#each steps as s}
        <li class="border-t border-ink/20 pt-5">
          <h3 class="font-display text-2xl leading-tight">{s.title}</h3>
          <p class="mt-2 text-[17px] leading-relaxed text-ink-soft">{s.text}</p>
        </li>
      {/each}
    </ol>
  </div>
</section>
