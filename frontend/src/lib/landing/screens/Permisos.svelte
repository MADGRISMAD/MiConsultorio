<script lang="ts">
  const equipo: [string, string, boolean[]][] = [
    ['Dra. Ana Ruiz', 'Odontóloga', [true, true, true]],
    ['Dr. Luis Paredes', 'Médico general', [true, true, true]],
    ['Karla Núñez', 'Recepción', [true, false, false]],
    ['Tú', 'Administrador', [true, true, true]]
  ];
  const accesos = [['10:24', 'Dr. Luis Paredes'], ['09:12', 'Dra. Ana Ruiz']];
</script>

<div class="text-ink">
  <p class="font-display text-2xl leading-tight tracking-[-0.01em]">Permisos por rol</p>
  <p class="text-[15px] text-ink-soft">Quién puede abrir cada parte</p>
  <div class="mt-5 grid grid-cols-[1fr_3.4rem_4.9rem_3.6rem] items-stretch text-[15px] sm:grid-cols-[1fr_5.5rem_6.5rem_5.5rem]">
    <span></span>
    {#each ['Agenda', 'Expedientes', 'Historial'] as h}<span class="pb-2 text-center text-[13px] text-ink-soft sm:text-[14px]">{h}</span>{/each}
    {#each equipo as [nombre, rol, permisos]}
      <span class="border-t border-ink/15 py-3 leading-snug"><span class="block font-semibold">{nombre}</span><span class="block text-ink-soft">{rol}</span></span>
      {#each permisos as si}
        <span class="grid place-items-center border-t border-ink/15">
          {#if si}
            <svg viewBox="0 0 32 32" class="azul h-9 w-9" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 17C9 19 11 22 13 26C16 17 21 10 27 6" /></svg>
          {:else}
            <svg viewBox="0 0 32 32" class="h-8 w-8" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" aria-hidden="true"><path d="M10 14V10A6 6 0 0 1 22 10V14" stroke-width="2.4" /><rect x="6" y="14" width="20" height="14" fill="url(#ra-tinta)" /><circle cx="16" cy="20" r="2.400" fill="currentColor" /><path d="M16 20V25" stroke-width="2" /></svg>
          {/if}
        </span>
      {/each}
    {/each}
  </div>
  <div class="border-t border-ink/15 pt-4">
    <p class="font-display text-xl">Quién abrió el expediente de Jorge Medina</p>
    <ul class="mt-2">
      {#each accesos as [h, q], i}<li class="flex gap-4 py-2 text-[15px] {i ? 'border-t border-ink/15' : ''}"><span class="tabular-nums text-ink-soft">{h}</span><span>{q}</span></li>{/each}
    </ul>
  </div>
</div>
