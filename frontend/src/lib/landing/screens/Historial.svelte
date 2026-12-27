<script lang="ts">
  // La misma sonrisa en cada visita: los dientes se van alineando. giro/alto por pieza.
  const chueco: [number, number][] = [[-9, 3], [11, -3], [-7, 4], [9, -2], [-12, 3], [8, -3]];
  const suave = (f: number) => chueco.map(([g, a]) => [g * f, a * f] as [number, number]);
  const visitas = [
    { d: '12 feb', t: 'Valoración inicial', n: 'Radiografía panorámica', dientes: suave(1), arco: false },
    { d: '04 mar', t: 'Colocación de brackets', n: 'Arcada superior e inferior', dientes: suave(0.9), arco: true },
    { d: '21 mar', t: 'Consulta general', n: 'Dolor de garganta · tratamiento indicado', dientes: null, arco: false },
    { d: '08 abr', t: 'Primer ajuste', n: 'Sin molestias reportadas', dientes: suave(0.35), arco: true }
  ];
</script>

<div class="text-ink">
  <p class="font-display text-2xl leading-tight tracking-[-0.01em]">Diego Hernández</p>
  <p class="text-[15px] text-ink-soft">Historial clínico</p>
  <ol class="mt-5">
    {#each visitas as v}
      <li class="grid grid-cols-[3.25rem_1fr] items-center gap-x-3 border-t border-ink/15 py-3.5 sm:grid-cols-[4rem_1fr_11rem] sm:gap-x-5">
        <span class="self-start pt-0.5 text-[15px] tabular-nums text-ink-soft">{v.d}</span>
        <div class="text-[15px] leading-snug"><p class="text-[17px] font-semibold">{v.t}</p><p class="mt-0.5 text-ink-soft">{v.n}</p></div>
        <svg viewBox="0 0 176 58" class="col-start-2 mt-2 h-14 w-auto justify-self-start sm:col-start-3 sm:mt-0 sm:w-full" fill="none" stroke="currentColor" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true">
          {#if v.dientes}
            {#each v.dientes as [g, a], i}
              <g transform="translate({14 + i * 25} {8 + a}) rotate({g} 11 20)">
                <path d="M3 4C7 1 15 1 19 4C22 14 21 28 19 38C14 41 8 41 3 38C1 28 0 14 3 4Z" fill="rgb(var(--l-panel))" />
                <path d="M6 9V22M9 7V16" stroke-width="0.7" opacity="0.6" />
                {#if v.arco}<rect x="6.500" y="17" width="9" height="8" class="azul" stroke="currentColor" stroke-width="1.8" fill="rgb(var(--l-panel))" />{/if}
              </g>
            {/each}
            {#if v.arco}<path d={v.dientes.map(([, a], i) => `${i ? 'L' : 'M'}${25 + i * 25} ${29 + a}`).join('')} class="azul" stroke="currentColor" stroke-width="1.8" />{/if}
          {:else}
            <g transform="translate(14 0)">
              <path d="M8 22H118C124 22 128 25 128 29C128 33 124 36 118 36H8A7 7 0 0 1 8 22Z" />
              <path d="M8 29H92" class="rojo" stroke="currentColor" stroke-width="5" />
              {#each Array(9) as _, i}<path d="M{36 + i * 10} 22V{i % 4 ? 18 : 14}" stroke-width="1" />{/each}
              <text x="76" y="52" text-anchor="middle" font-size="13" fill="currentColor" stroke="none">37.8 °C</text>
            </g>
          {/if}
        </svg>
      </li>
    {/each}
  </ol>
  <p class="azul border-t border-ink/15 pt-3 text-[15px] font-medium">Tratamiento en curso · 2 de 4</p>
</div>
