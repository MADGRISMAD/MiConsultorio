<script lang="ts">
  import Agenda from './screens/Agenda.svelte';
  import Expediente from './screens/Expediente.svelte';
  import Historial from './screens/Historial.svelte';

  const herramientas = [
    { title: 'Organiza las citas de tu equipo', text: 'Crea, reprograma o cancela en segundos. Odontología y medicina general en la misma vista, sin empalmes ni recados perdidos.', Screen: Agenda },
    { title: 'El paciente completo, en una pantalla', text: 'Datos generales, antecedentes, alergias y hábitos de salud. Se capturan una vez y quedan siempre a la mano. Búscalo por CURP al instante.', Screen: Expediente },
    { title: 'Cada consulta, en su lugar', text: 'El historial se ordena solo. Llega a la consulta sabiendo qué pasó la vez anterior, sea una limpieza o un control de presión.', Screen: Historial }
  ];
</script>

<section id="funciones" class="scroll-mt-20 bg-desk">
  <div class="mx-auto grid max-w-[1360px] gap-12 px-5 py-16 sm:px-8 lg:grid-cols-[1fr_1.5fr] lg:gap-20 lg:py-28">
    <div class="lg:sticky lg:top-32 lg:self-start">
      <h2 class="font-display text-[clamp(2.25rem,4.4vw,4rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">Tu consulta, en orden.</h2>
      <p class="mt-5 max-w-md text-lg leading-relaxed text-ink-soft [text-wrap:pretty]">Tres herramientas que reemplazan la libreta, el archivero y las hojas de cálculo.</p>
    </div>
    <ul class="space-y-16 lg:space-y-24">
      {#each herramientas as { title, text, Screen }}
        <li>
          <div aria-hidden="true" class="rounded-xl bg-panel p-5 shadow-[0_30px_60px_-34px_rgb(var(--l-shade)/0.4)] sm:p-8"><Screen /></div>
          <h3 class="mt-7 font-display text-[1.75rem] leading-tight tracking-[-0.02em] sm:text-4xl">{title}</h3>
          <p class="mt-3 max-w-xl text-lg leading-relaxed text-ink-soft [text-wrap:pretty]">{text}</p>
        </li>
      {/each}
    </ul>
  </div>
</section>
