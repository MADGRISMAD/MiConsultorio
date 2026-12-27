<script lang="ts">
  import Lamina from './Lamina.svelte';
  import { registerHref } from './data';
  import { btn } from './motion';
</script>

<section id="contacto" class="scroll-mt-20 border-t border-ink/15">
  <div class="mx-auto grid max-w-[1360px] gap-10 px-5 pt-16 sm:px-8 lg:grid-cols-[1.1fr_1fr] lg:items-center lg:gap-20 lg:pt-0">
    <div class="lg:py-28">
      <h2 class="font-display text-[clamp(2.5rem,5vw,4.75rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">Pruébalo con tu especialidad.</h2>
      <p class="mt-6 max-w-md text-xl leading-relaxed text-ink-soft [text-wrap:pretty]">14 días gratis en el plan Básico, sin plazo forzoso.</p>
      <a href={registerHref} class="{btn} mt-9 h-14 bg-ink px-8 text-[17px] text-paper hover:bg-signal">Probar gratis</a>
    </div>
    <figure class="lg:pt-16">
      <Lamina n="escena" w={1000} h={1223} alt="Grabado de René Laënnec escuchando el pecho de un paciente en 1816" class="w-full" />
      <figcaption class="py-3 text-[14px] text-ink-soft">René Laënnec, inventor del estetoscopio, con un paciente en 1816.</figcaption>
    </figure>
  </div>
</section>
