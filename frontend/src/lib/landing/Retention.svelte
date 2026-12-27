<script lang="ts">
  import Lamina from './Lamina.svelte';

  const puntos = [
    { title: 'Recuerda la próxima visita', text: 'Vacunas, limpieza a los 6 meses o lo que tú recomiendes: el paciente recibe un correo con una liga para agendar.' },
    { title: 'Felicita en su cumpleaños', text: 'Cada paciente recibe un correo en su cumpleaños con el nombre de tu consultorio, y puede darse de baja en un clic.' },
    { title: 'Aprovecha cada cancelación', text: 'Si alguien cancela, Caresia avisa al primero de la lista y le aparta el lugar unos minutos.' }
  ];
</script>

<section id="retencion" class="l-deep scroll-mt-20 overflow-x-clip bg-ink text-paper">
  <div class="mx-auto grid max-w-[1360px] gap-12 px-5 py-16 sm:px-8 lg:grid-cols-[1fr_1.05fr] lg:items-center lg:gap-20 lg:py-28">
    <Lamina n="psicologia" w={860} h={771} class="mx-auto w-full max-w-md lg:-ml-24 lg:w-[115%] lg:max-w-none" />
    <div>
      <h2 class="font-display text-[clamp(2.25rem,4.4vw,4rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">Caresia se acuerda de tus pacientes por ti.</h2>
      <p class="mt-5 max-w-lg text-lg leading-relaxed text-paper/75 [text-wrap:pretty]">Un consultorio crece con pacientes que regresan. Caresia se encarga de recordárselos por correo.</p>
      <dl class="mt-10 divide-y divide-paper/20 border-y border-paper/20">
        {#each puntos as p}
          <div class="py-6">
            <dt class="font-display text-2xl leading-tight">{p.title}</dt>
            <dd class="mt-2 max-w-lg text-[17px] leading-relaxed text-paper/75">{p.text}</dd>
          </div>
        {/each}
      </dl>
    </div>
  </div>
</section>
