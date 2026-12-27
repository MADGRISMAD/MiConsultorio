<script lang="ts">
  import Lamina from './Lamina.svelte';
  import { registerHref } from './data';
  import { btn } from './motion';

  // La misma mano según quién la mira, y lo que Caresia le muestra a cada quien (funciones que existen en la app).
  const manos = [
    { n: 'mano-hueso', w: 640, h: 1161, area: 'Ortopedia', ve: 'Esquema corporal con zonas de dolor', alt: 'Grabado de los huesos de la mano', sube: -10 },
    { n: 'mano-musculo', w: 640, h: 1141, area: 'Fisioterapia', ve: 'Comparación con la visita anterior', alt: 'Grabado de los músculos de la mano', sube: -70 },
    { n: 'mano-piel', w: 700, h: 1149, area: 'Dermatología', ve: 'Fototipo y antecedentes de la piel', alt: 'Grabado de la piel de la mano', sube: -130 }
  ];
</script>

<section id="inicio" class="mx-auto max-w-[1360px] pb-16 pt-28 sm:pt-32 lg:pb-24">
  <h1 class="px-5 font-display text-[clamp(2.5rem,4.85vw,4.45rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance] sm:px-8 lg:whitespace-nowrap">La misma mano, vista por tres especialistas.</h1>
  <div class="mt-6 grid gap-10 lg:mt-10 lg:grid-cols-[21rem_minmax(0,1fr)] lg:gap-6">
    <div class="px-5 sm:px-8 lg:pr-0 lg:pt-10">
      <p class="max-w-md text-lg leading-relaxed text-ink-soft [text-wrap:pretty] sm:text-xl">Caresia es el sistema para consultorios que cambia el expediente según tu especialidad. Con agenda, recetas y cobros en el mismo lugar.</p>
      <div class="mt-8 flex flex-wrap items-center gap-x-6 gap-y-3">
        <a href={registerHref} class="{btn} h-14 bg-ink px-7 text-[17px] text-paper hover:bg-signal">Probar gratis 14 días</a>
        <a href="#precios" class="py-2 text-[17px] font-medium underline decoration-ink/30 underline-offset-[6px] transition-colors hover:decoration-ink">Ver precios</a>
      </div>
    </div>
    <ul class="flex snap-x snap-mandatory gap-5 overflow-x-auto px-5 pb-2 [scrollbar-width:none] sm:grid sm:grid-cols-3 sm:overflow-visible sm:px-8 lg:gap-8 lg:pl-0">
      {#each manos as m, i}
        <li class="w-[68vw] flex-none snap-center sm:w-auto">
          <div class="subir-scroll" style="--sube: {m.sube}px">
            <Lamina n={m.n} w={m.w} h={m.h} alt={m.alt} modo="carga" d={0.1 + i * 0.22} prioridad class="mx-auto h-[25rem] w-auto max-w-full object-contain sm:h-auto sm:max-h-[60vh] lg:h-[62vh] lg:max-h-[38rem] lg:min-h-[26rem]" />
            <p class="mt-4 text-center"><strong class="block text-lg font-semibold">{m.area}</strong><span class="mt-0.5 block text-[15px] leading-snug text-ink-soft [text-wrap:balance]">{m.ve}</span></p>
          </div>
        </li>
      {/each}
    </ul>
  </div>
</section>
