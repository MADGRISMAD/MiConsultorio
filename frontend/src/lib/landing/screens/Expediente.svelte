<script lang="ts">
  const datos = [['CURP', 'MEJJ720312HDFDRR04'], ['Edad', '54 años'], ['Peso', '78 kg'], ['Estatura', '172 cm'], ['Ocupación', 'Contador'], ['Actividad física', '3 veces / semana']];
  const antecedentes: [string, boolean][] = [['Diabetes', true], ['Alergias', true], ['Cardiopatías', false], ['Cirugías', false], ['Fracturas', false], ['Transfusiones', false]];
</script>

<div class="text-ink">
  <div class="flex items-end gap-5">
    <svg viewBox="0 0 96 112" class="h-28 w-24 flex-none" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
      <rect x="1" y="1" width="94" height="110" /><rect x="4.500" y="4.500" width="87" height="103" fill="url(#ra-tinta)" stroke-width="0.6" opacity="0.35" />
      <path d="M12 107C13 92 21 86 38 82L38 72C31 66 28 57 28 45C28 29 36 20 48 20C60 20 68 29 68 45C68 57 65 66 58 72L58 82C75 86 83 92 84 107Z" fill="rgb(var(--l-panel))" />
      <path d="M28 46C27 30 34 17 49 16C63 16 70 28 68 46C66 38 63 34 60 31C52 35 40 35 34 32C31 36 29 40 28 46Z" fill="url(#ra-tinta)" />
      <path d="M38 82L48 94L58 82M48 94V107M36 47H41M55 47H60M48 48L46.500 57H49.500M43 63.500Q48 66 53 63.500" />
    </svg>
    <div class="pb-1"><p class="font-display text-[1.75rem] leading-tight tracking-[-0.01em]">Jorge Medina</p><p class="text-[15px] text-ink-soft">Expediente</p></div>
  </div>
  <dl class="mt-6 grid grid-cols-2 gap-x-6 sm:grid-cols-3">
    {#each datos as [l, v]}
      <div class="border-t border-ink/15 py-2.5 {l === 'CURP' ? 'col-span-2 sm:col-span-1' : ''}"><dt class="text-[14px] text-ink-soft">{l}</dt><dd class="text-[15px] font-medium">{v}</dd></div>
    {/each}
  </dl>
  <div class="border-t border-ink/15 pt-4">
    <p class="font-display text-xl">Antecedentes patológicos</p>
    <ul class="mt-3 grid grid-cols-2 gap-x-6 gap-y-2.5 text-[15px] sm:grid-cols-3">
      {#each antecedentes as [t, si]}
        <li class="flex items-center gap-2.5 {si ? 'font-semibold' : 'text-ink-soft'}">
          <svg viewBox="0 0 24 24" class="h-6 w-6 flex-none overflow-visible" fill="none" stroke="currentColor" aria-hidden="true">
            <rect x="4" y="4" width="16" height="16" stroke-width="1.3" />
            {#if si}<path d="M2.500 4.500C9 9 15 15 21.500 22M21 1.500C15 8 9 15 3 21" class="rojo" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" />{/if}
          </svg>
          <span>{t}</span>
        </li>
      {/each}
    </ul>
  </div>
  <p class="rojo mt-5 border-t border-ink/15 pt-3 text-[15px] font-medium">Alergia a penicilina</p>
</div>
