<script lang="ts">
  const modulos = [
    { title: 'Cobros y caja', nota: 'Desde Crecimiento', text: 'Al terminar la consulta, la cuenta pasa sola a caja: sin capturar dos veces.', puntos: ['Punto de venta, caja con corte e inventario', 'Terminal y ligas de Mercado Pago, y facturación CFDI'] },
    { title: 'Recetas', nota: '', text: 'Con alertas de alergias antes de recetar y dosis por peso.', puntos: ['Código QR para verificar la receta'] },
    { title: 'Portal del paciente', nota: '', text: 'Tus pacientes reservan en línea y consultan sus citas, recetas y vacunas.', puntos: [] },
    { title: 'Reportes', nota: '', text: 'Cómo va tu consultorio, con números reales y exportables.', puntos: ['Consultas, ausentismo, ocupación y tiempos de espera', 'Pacientes nuevos, recurrentes y los que no vuelven'] }
  ];
</script>

<section id="incluye" class="scroll-mt-20">
  <div class="mx-auto max-w-[1360px] px-5 py-16 sm:px-8 lg:py-28">
    <div class="grid gap-5 lg:grid-cols-[1.5fr_1fr] lg:items-end lg:gap-16">
      <h2 class="font-display text-[clamp(2.25rem,4.4vw,4rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">También resuelve lo administrativo.</h2>
      <p class="max-w-lg text-lg leading-relaxed text-ink-soft [text-wrap:pretty]">Del primer mensaje de la recepción al reporte del mes, en un solo sistema.</p>
    </div>
    <dl class="mt-12 divide-y divide-ink/15 border-t border-ink/15">
      {#each modulos as m}
        <div class="grid gap-3 py-8 lg:grid-cols-[1fr_1.3fr_1.3fr] lg:gap-12">
          <dt class="font-display text-3xl leading-tight tracking-[-0.02em]">{m.title}{#if m.nota}<span class="mt-1 block font-body text-[15px] font-normal tracking-normal text-ink-soft">{m.nota}</span>{/if}</dt>
          <dd class="text-lg leading-relaxed [text-wrap:pretty]">{m.text}</dd>
          <dd class="space-y-1.5 text-[17px] leading-relaxed text-ink-soft">{#each m.puntos as p}<p>{p}</p>{/each}</dd>
        </div>
      {/each}
    </dl>
  </div>
</section>
