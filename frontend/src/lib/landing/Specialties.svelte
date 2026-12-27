<script lang="ts">
  import Icon from './Icon.svelte';
  import Lamina from './Lamina.svelte';
  import SpecialtyArt from './SpecialtyArt.svelte';
  import { specialties } from './data';
  import { especialidades } from './especialidades';

  // Cada especialidad: una maqueta de producto propia (SpecialtyArt) y sus dos funciones distintivas.
  const items = [
    { kind: 'dental', n: 'dental', w: 860, h: 758, tab: 'Dental', area: 'Odontología', text: 'Citas cortas y seguidas, y tratamientos de varias sesiones.', chips: ['Odontograma con historial de versiones', 'Planes por fases, con presupuesto y firma'] },
    { kind: 'medico', n: 'medico', w: 760, h: 1212, tab: 'Médico', area: 'Medicina general e interna', text: 'Conoce a tu paciente antes de que entre y dale seguimiento consulta tras consulta.', chips: ['Diagnósticos CIE-10 y signos vitales', 'Recetas con alertas de alergias y dosis'] },
    { kind: 'nutricion', n: 'nutricion', w: 860, h: 948, tab: 'Nutrición', area: 'Nutrición', text: 'De las medidas al menú de la semana, con el cálculo hecho por ti o con ayuda de IA.', chips: ['Plan de 7 días con macronutrientes', 'Seguimiento de peso y citas'] },
    { kind: 'veterinaria', n: 'veterinaria', w: 1100, h: 599, tab: 'Veterinaria', area: 'Veterinaria', text: 'El propietario primero y todas sus mascotas juntas, aunque se llamen igual.', chips: ['Varias mascotas por propietario', 'Carnet de vacunación y desparasitación'] },
    { kind: 'pediatria', n: 'pediatria', w: 900, h: 1313, tab: 'Pediatría y más', area: 'Pediatría, ginecología y dermatología', text: 'Cada especialidad pide sus propios datos; Caresia pregunta solo lo que te sirve.', chips: ['Curvas de crecimiento y vacunas', 'Antecedentes ginecológicos y fototipo'] },
    { kind: 'psicologia', n: 'psicologia', w: 860, h: 771, tab: 'Psicología y Terapia', area: 'Psicología y Terapia', text: 'Sesiones y notas con la reserva que tu práctica necesita.', chips: ['Notas privadas, solo para ti', 'Consentimiento firmado en pantalla'] },
    { kind: 'rehab', n: 'rehabilitacion', w: 560, h: 1332, tab: 'Rehabilitación', area: 'Fisioterapia, quiropráctica y ortopedia', text: 'Dónde duele, cuánto y cómo evoluciona, a la vista.', chips: ['Esquema corporal con zonas de dolor', 'Comparación con la visita anterior'] }
  ];

  let active = $state(0);
  const cur = $derived(items[active]);
  // páginas propias de cuatro giros (enlace real, para personas y buscadores)
  const page = $derived(especialidades.find((x) => x.tab === cur.tab));
  const btns: HTMLButtonElement[] = [];

  function onKey(e: KeyboardEvent) {
    const d = ['ArrowDown', 'ArrowRight'].includes(e.key) ? 1 : ['ArrowUp', 'ArrowLeft'].includes(e.key) ? -1 : 0;
    if (!d) return;
    e.preventDefault();
    active = (active + d + items.length) % items.length;
    btns[active]?.focus();
    btns[active]?.scrollIntoView({ block: 'nearest', inline: 'center' });
  }
</script>

<section id="especialidades" class="scroll-mt-20 border-t border-ink/15">
  <div class="mx-auto max-w-[1360px] px-5 py-16 sm:px-8 lg:py-24">
    <div class="grid gap-5 lg:grid-cols-[1.5fr_1fr] lg:items-end lg:gap-16">
      <h2 class="font-display text-[clamp(2.25rem,4.4vw,4rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">El expediente cambia con tu especialidad.</h2>
      <p class="max-w-lg text-lg leading-relaxed text-ink-soft [text-wrap:pretty]">Elige tu giro y Caresia ajusta formularios, secciones y reportes. Si atiendes más de uno, conviven en el mismo consultorio.</p>
    </div>

    <div role="tablist" aria-label="Especialidades" tabindex="-1" onkeydown={onKey} class="relative -mx-5 mt-10 flex gap-7 overflow-x-auto border-b border-ink/15 px-5 [scrollbar-width:none] sm:mx-0 sm:px-0 lg:justify-between lg:gap-4">
      {#each items as it, i}
        <button
          bind:this={btns[i]}
          role="tab"
          id="sp-tab-{i}"
          aria-selected={active === i}
          aria-controls="sp-panel"
          tabindex={active === i ? 0 : -1}
          onclick={() => (active = i)}
          class="-mb-px min-h-14 flex-none whitespace-nowrap border-b-[3px] text-[17px] font-medium transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-signal {active === i ? 'border-ink text-ink' : 'border-transparent text-ink-soft hover:text-ink'}">{it.tab}</button
        >
      {/each}
    </div>

    <div id="sp-panel" role="tabpanel" tabindex="0" aria-labelledby="sp-tab-{active}" class="mt-10 grid gap-10 focus-visible:outline-none lg:grid-cols-[1.2fr_1fr] lg:items-center lg:gap-16">
      {#key active}
        <div class="flex h-[21rem] items-center justify-center sm:h-[30rem] lg:h-[40rem]">
          <Lamina n={cur.n} w={cur.w} h={cur.h} modo="carga" class="h-full w-full object-contain" />
        </div>
        <div>
          <h3 class="font-display text-3xl leading-tight tracking-[-0.02em] sm:text-4xl">{cur.area}</h3>
          <p class="mt-3 max-w-md text-lg leading-relaxed text-ink-soft">{cur.text}</p>
          <div class="mt-7 rounded-xl bg-panel p-5 ring-1 ring-ink/20 sm:p-7">
            <SpecialtyArt kind={cur.kind} />
          </div>
          <ul class="mt-6 space-y-2.5 text-[17px]">
            {#each cur.chips as c}
              <li class="flex gap-3 leading-snug"><Icon name="check" class="mt-1 h-4 w-4 flex-none text-signal" strokeWidth={2.4} />{c}</li>
            {/each}
          </ul>
          {#if page}<p class="mt-6"><a href={page.path} class="text-[17px] font-medium underline decoration-ink/30 underline-offset-[6px] transition-colors hover:decoration-ink">{page.h1}</a></p>{/if}
        </div>
      {/key}
    </div>

    <p class="mt-14 border-t border-ink/15 pt-6 text-[16px] leading-relaxed text-ink-soft"><strong class="font-semibold text-ink">También atiende:</strong> <span>{specialties.join(' · ')}</span></p>
    <p class="mt-2 text-[16px] leading-relaxed text-ink-soft"><strong class="font-semibold text-ink">Páginas por especialidad:</strong> {#each especialidades as sp, i}<a href={sp.path} class="text-ink underline decoration-ink/30 underline-offset-4 hover:decoration-ink">{sp.tab}</a>{i < especialidades.length - 1 ? ' · ' : ''}{/each}</p>
  </div>
</section>
