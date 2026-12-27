<script lang="ts">
  /**
   * Láminas de ejemplo por especialidad: dibujo a tinta con anotaciones a lápiz azul (hecho) y rojo (atención),
   * como se marca un odontograma en papel. Usan los tokens de la landing, así que siguen el tema claro y oscuro.
   */
  let { kind }: { kind: string } = $props();

  // ── Dental: arcadas de perfil, una silueta por tipo de pieza (raíz arriba, corona abajo) ──
  type Pieza = { w: number; d: string; raya: string };
  const incisivo: Pieza = { w: 23, d: 'M6 46C6 30 8 12 11.5 5C15 12 17 30 17 46C21 54 21 66 19.5 74C15 76 8 76 3.5 74C2 66 2 54 6 46Z', raya: 'M6 46Q11.500 50 17 46M12 14V34M14 22V38' };
  const canino: Pieza = { w: 24, d: 'M6 46C6 26 8 6 12 0C16 6 18 26 18 46C22 54 21.500 64 19 70L12 78L5 70C2.500 64 2 54 6 46Z', raya: 'M6 46Q12 50 18 46M12.500 10V34M15 20V38' };
  const premolar: Pieza = { w: 25, d: 'M5.500 46C5.500 30 8 14 12.500 7C17 14 19.500 30 19.500 46C23.500 54 23 66 20 71C17 74 15 71 12.500 70C10 71 8 74 5 71C2 66 1.500 54 5.500 46Z', raya: 'M5.500 46Q12.500 50 19.500 46M13 16V34M16 24V38M12.500 70V63' };
  const molar: Pieza = { w: 36, d: 'M5 46C3 32 4 14 8 8C12 12 13 26 16 33C17 35 19 35 20 33C23 26 24 12 28 8C32 14 33 32 31 46C35 54 35 66 31 71C28 74 25 71 22 70C20 72.500 16 72.500 14 70C11 71 8 74 5 71C1 66 1 54 5 46Z', raya: 'M5 46Q18 51 31 46M8 16C8 26 9 32 11 38M28 16C28 26 28 32 26 39M14 70L15 63M22 70L21 63' };
  const media = [incisivo, incisivo, canino, premolar, premolar, molar, molar, molar];
  const arcada = (izq: number, der: number) => {
    let x = 0;
    return [...media.map((p, i) => ({ p, n: izq * 10 + i + 1 })).reverse(), ...media.map((p, i) => ({ p, n: der * 10 + i + 1 }))].map((t) => {
      const o = { ...t, x };
      x += t.p.w + 2;
      return o;
    });
  };
  const superior = arcada(1, 2);
  const inferior = arcada(4, 3);
  const ancho = superior.reduce((s, t) => s + t.p.w + 2, 0);
  const marca: Record<number, 'tratado' | 'caries' | 'ausente'> = { 16: 'tratado', 24: 'tratado', 26: 'caries', 38: 'ausente', 46: 'tratado', 35: 'caries' };

  // ── Médico: cada visita es un trazo de la diastólica a la sistólica ──
  const presion = [[138, 91], [134, 89], [131, 86], [126, 84], [122, 81], [120, 80]];
  const yP = (v: number) => 128 - (v - 70) * 1.5;

  const menu = [['Desayuno', 'Avena con manzana y nuez', 420], ['Comida', 'Pollo asado, arroz y nopales', 650], ['Cena', 'Quesadillas y ensalada', 480], ['Colaciones', 'Fruta y yogur', 300]];

  const carnet = [
    ['Rabia', '12 feb', '04 mar'],
    ['Triple', '12 feb', '04 mar'],
    ['Desparasitación', '', '21 mar']
  ];

  // ── Pediatría: meses 0 a 12 (x) y kilos (y) ──
  const xM = (m: number) => 34 + m * 27;
  const yK = (k: number) => 172 - (k - 2) * 15.5;
  const curva = (v: number[]) => v.map((k, i) => [xM(i * 3), yK(k)]).reduce((d, [x, y], i, a) => (i ? `${d} C${(a[i - 1][0] + x) / 2} ${a[i - 1][1] - (a[i - 1][1] - y) * 0.7} ${(a[i - 1][0] + x) / 2} ${y + (a[i - 1][1] - y) * 0.2} ${x} ${y}` : `M${x} ${y}`), '');
  const percentiles: [string, number[]][] = [['97', [4.3, 7.9, 9.7, 10.9, 11.8]], ['50', [3.3, 6.4, 7.9, 8.9, 9.6]], ['3', [2.5, 5.1, 6.4, 7.2, 7.8]]];
  const nino = [[0, 3.1], [2, 5.2], [4, 6.7], [6, 7.6], [8, 8.3]];

  const animo = [4, 5, 5, 6, 6, 7];
  const xS = (i: number) => 34 + i * 62;
  const yS = (v: number) => 126 - v * 11;

  // Mitad derecha del cuerpo; la izquierda es su reflejo.
  const cuerpo = 'M60 3C68 3 73 9 73 18C73 28 68 37 60 38M66.500 34L67 45C70 51 84 52 90 58C97 64 97 78 99 92C101 108 106 124 108 142C112 150 112 160 107 166C103 168 101 160 101 152C100 144 95 128 92 116C89 104 87 92 85 82C83 96 81 104 82 116C83 128 88 136 88 150C88 172 82 190 80 208C84 222 82 240 78 254C76 264 75 270 76 276C82 282 84 287 80 288L66 288C64 284 66 276 66 268C65 254 62 238 64 224C65 214 63 206 63 198C62 182 61 168 60 154';
  const frente = 'M64 56Q74 53 84 58M64 78Q74 86 83 76M60 60V112M68 130Q64 144 60 150M68 206Q73 212 78 206';
  const espalda = 'M60 44V136M66 62Q80 66 80 82Q72 88 66 78M62 140Q76 146 86 142M60 138V160Q74 170 86 158M68 206Q73 202 78 206M71 224Q75 236 72 248';

  const cab = 'text-[15px] text-ink-soft';
  const fila = 'flex items-baseline justify-between gap-4 border-t border-ink/15 py-2.5 text-[15px]';
</script>

{#snippet titulo(t: string, s: string)}
  <p class="font-display text-2xl leading-tight tracking-[-0.01em]">{t}</p>
  <p class={cab}>{s}</p>
{/snippet}

{#snippet sello(t: string)}
  <span class="azul inline-grid h-12 w-12 -rotate-6 place-items-center rounded-full border-2 border-current text-center text-[12px] font-semibold leading-[1.05] outline outline-1 -outline-offset-[6px] outline-current/40"><span class="w-8">{t}</span></span>
{/snippet}

<div class="arte text-ink">
  <svg width="0" height="0" class="absolute" aria-hidden="true">
    <defs>
      <pattern id="ra-azul" width="4" height="4" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0 0V4" class="azul" stroke="currentColor" stroke-width="2.6" /></pattern>
      <pattern id="ra-rojo" width="4" height="4" patternUnits="userSpaceOnUse" patternTransform="rotate(-45)"><path d="M0 0V4" class="rojo" stroke="currentColor" stroke-width="2.6" /></pattern>
      <pattern id="ra-tinta" width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0 0V5" stroke="currentColor" stroke-width="1.1" /></pattern>
    </defs>
  </svg>

  {#if kind === 'dental'}
    {@render titulo('Mariana López', 'Odontograma')}
    <svg viewBox="-2 -16 {ancho + 2} 206" class="mt-5 w-full" fill="none" stroke="currentColor" stroke-width="1.3" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true">
      {#each [superior, inferior] as fila, f}
        {#each fila as { p, n, x }}
          {@const m = marca[n]}
          <g transform={f ? `translate(${x} 172) scale(1 -1)` : `translate(${x} 0)`} opacity={m === 'ausente' ? 0.55 : 1}>
            {#if m === 'tratado'}<path d={p.d} fill="url(#ra-azul)" stroke="none" style="clip-path: inset(50px 0 0 0)" />{/if}
            <path d={p.d} stroke-dasharray={m === 'ausente' ? '3 4' : undefined} />
            {#if m !== 'ausente'}<path d={p.raya} stroke-width="0.7" opacity="0.6" />{/if}
            {#if m === 'caries'}<circle cx={p.w / 2} cy="61" r="6.500" class="rojo" fill="currentColor" stroke="none" />{/if}
          </g>
          <text x={x + p.w / 2} y={f ? 187 : -6} text-anchor="middle" font-size="9.500" fill="currentColor" stroke="none" opacity="0.7">{n}</text>
        {/each}
      {/each}
    </svg>
    <ul class="mt-3 flex flex-wrap gap-x-5 gap-y-1 text-[14px] text-ink-soft">
      <li class="flex items-center gap-2"><svg class="h-3.5 w-3.5" aria-hidden="true"><rect width="14" height="14" fill="url(#ra-azul)" /></svg><span>Tratado</span></li>
      <li class="flex items-center gap-2"><i class="rojo h-3 w-3 rounded-full bg-current"></i><span>Caries</span></li>
      <li class="flex items-center gap-2"><i class="h-3.5 w-3 rounded-sm border border-dashed border-ink/60"></i><span>Ausente</span></li>
    </ul>
    <ol class="mt-5">
      {#each [['Fase 1 · Limpieza', 'Terminada', 'azul'], ['Fase 2 · Resina', 'En curso', 'rojo'], ['Fase 3 · Control', 'Pendiente', 'text-ink-soft']] as [t, e, c]}
        <li class={fila}><span>{t}</span><span class="font-medium {c}">{e}</span></li>
      {/each}
    </ol>
  {:else if kind === 'medico'}
    {@render titulo('Consulta de hoy', 'Signos vitales')}
    <dl class="mt-5 grid grid-cols-2 gap-y-4 border-y border-ink/15 py-4 sm:grid-cols-[1.75fr_1fr_1.25fr_0.9fr]">
      {#each [['Presión', '120/80', 'mmHg'], ['Pulso', '72', 'lpm'], ['Temperatura', '36.6', '°C'], ['Saturación', '98', '%']] as [l, v, u]}
        <div><dt class="text-[14px] text-ink-soft">{l}</dt><dd class="mt-0.5 font-display text-[1.7rem] leading-none">{v}<span class="ml-1 font-body text-[13px] font-normal text-ink-soft">{u}</span></dd></div>
      {/each}
    </dl>
    <p class="mt-5 text-[15px] font-medium">Presión en las últimas seis visitas</p>
    <svg viewBox="0 0 400 150" class="mt-2 w-full" fill="none" stroke="currentColor" aria-hidden="true">
      <rect x="34" y={yP(120)} width="366" height={yP(80) - yP(120)} fill="url(#ra-tinta)" stroke="none" opacity="0.22" />
      {#each [80, 120] as v}<path d="M34 {yP(v)}H400" stroke-width="0.8" opacity="0.5" /><text x="26" y={yP(v) + 4} text-anchor="end" font-size="12" fill="currentColor" stroke="none" opacity="0.75">{v}</text>{/each}
      {#each presion as [s, d], i}
        {@const x = 66 + i * 60}
        <g class={s > 130 ? 'rojo' : 'azul'} stroke-width="2.4" stroke-linecap="round"><path d="M{x} {yP(s)}V{yP(d)}M{x - 9} {yP(s)}h18M{x - 9} {yP(d)}h18" /></g>
      {/each}
    </svg>
    <ul class="mt-4">
      <li class={fila}><span>Faringitis aguda</span><span class="text-ink-soft">CIE-10 · J02.9</span></li>
      <li class="rojo {fila} font-medium"><span>Alergia a penicilina</span></li>
    </ul>
  {:else if kind === 'nutricion'}
    {@render titulo('Plan de 7 días', '1,850 kcal al día')}
    <div class="mt-5 grid items-center gap-6 sm:grid-cols-[11.5rem_1fr]">
      <div>
        <svg viewBox="0 0 200 200" class="mx-auto w-full max-w-[13rem]" fill="none" stroke="currentColor" stroke-width="1.4" aria-hidden="true">
          <circle cx="100" cy="100" r="97" /><circle cx="100" cy="100" r="92" stroke-width="0.6" />
          <path d="M100 100V32A68 68 0 0 1 100 168Z" fill="url(#ra-azul)" />
          <path d="M100 100V168A68 68 0 0 1 32 100Z" fill="url(#ra-tinta)" />
          <path d="M100 100H32A68 68 0 0 1 100 32Z" />
          <g fill="currentColor" stroke="none" opacity="0.55">{#each [[70, 62], [84, 50], [58, 80], [80, 78], [90, 66], [68, 90], [48, 92], [92, 88]] as [x, y]}<circle cx={x} cy={y} r="1.700" />{/each}</g>
        </svg>
      </div>
      <ul class="border-b border-ink/15">
        {#each menu as [m, c, k]}
          <li class="flex items-start justify-between gap-3 border-t border-ink/15 py-2 text-[15px] leading-snug"><span><strong class="block font-semibold">{m}</strong><span class="text-ink-soft">{c}</span></span><span class="tabular-nums">{k}</span></li>
        {/each}
      </ul>
    </div>
    <ul class="mt-5 flex flex-wrap gap-x-5 gap-y-1 text-[14px] text-ink-soft">
      {#each [['Carbohidratos 50%', 'ra-azul'], ['Proteínas 25%', 'ra-tinta'], ['Grasas 25%', '']] as [t, r]}
        <li class="flex items-center gap-2"><svg class="h-3.5 w-3.5" aria-hidden="true"><rect x=".5" y=".5" width="13" height="13" fill={r ? `url(#${r})` : 'none'} stroke="currentColor" stroke-width="0.8" /></svg><span>{t}</span></li>
      {/each}
    </ul>
    <p class="mt-4 border-t border-ink/15 pt-3 text-[15px] text-ink-soft">Borrador con IA · tú lo revisas y lo ajustas</p>
  {:else if kind === 'veterinaria'}
    {@render titulo('Jorge Medina', 'Propietario de dos mascotas')}
    <div class="mt-5 grid grid-cols-[1fr_5.5rem_5.5rem] items-center text-center text-[15px] sm:grid-cols-[1fr_7rem_7rem]">
      <span></span>
      {#each [['Luna', 'Labrador', '3 años'], ['Miel', 'Gato', '5 años']] as [n, r, e]}
        <div class="pb-3"><p class="font-display text-2xl leading-tight">{n}</p><p class="text-[14px] leading-snug text-ink-soft"><span class="block">{r}</span><span class="block">{e}</span></p></div>
      {/each}
      {#each carnet as [v, a, b]}
        <span class="self-stretch border-t border-ink/15 pt-6 text-left leading-tight">{v}</span>
        {#each [a, b] as f}
          <span class="grid h-[4.5rem] place-items-center border-t border-ink/15">
            {#if f}{@render sello(f)}{:else}<span class="rojo grid h-12 w-12 place-items-center rounded-full border-2 border-dashed border-current text-[12px] font-semibold leading-[1.05]"><span class="w-8">Toca hoy</span></span>{/if}
          </span>
        {/each}
      {/each}
    </div>
    <p class="border-t border-ink/15 pt-3 text-[15px] text-ink-soft">Próxima vacuna de Luna: 12 de febrero</p>
  {:else if kind === 'pediatria'}
    {@render titulo('Curva de crecimiento', 'Peso en kilos, de 0 a 12 meses')}
    <svg viewBox="0 0 400 198" class="mt-4 w-full" fill="none" stroke="currentColor" aria-hidden="true">
      {#each [4, 6, 8, 10, 12] as k}<path d="M34 {yK(k)}H358" stroke-width="0.6" opacity="0.28" /><text x="26" y={yK(k) + 4} text-anchor="end" font-size="12" fill="currentColor" stroke="none" opacity="0.75">{k}</text>{/each}
      {#each [0, 3, 6, 9, 12] as m}<path d="M{xM(m)} 10V172" stroke-width="0.6" opacity="0.28" /><text x={xM(m)} y="190" text-anchor="middle" font-size="12" fill="currentColor" stroke="none" opacity="0.75">{m}</text>{/each}
      {#each percentiles as [p, v]}<path d={curva(v)} stroke-width={p === '50' ? 1.6 : 1} stroke-dasharray={p === '50' ? undefined : '5 4'} /><text x="366" y={yK(v[4]) + 4} font-size="12" fill="currentColor" stroke="none">P{p}</text>{/each}
      <g class="azul"><path d={nino.map(([m, k], i) => `${i ? 'L' : 'M'}${xM(m)} ${yK(k)}`).join('')} stroke-width="2.6" stroke-linejoin="round" />{#each nino as [m, k], i}<circle cx={xM(m)} cy={yK(k)} r={i === nino.length - 1 ? 6 : 3.5} fill="currentColor" stroke="none" />{/each}</g>
    </svg>
    <ul class="mt-4">
      {#each [['Hexavalente · 2.ª dosis', true], ['Rotavirus', true], ['Neumococo · refuerzo', false]] as [t, ok]}
        <li class={fila}><span>{t}</span><span class="font-medium {ok ? 'azul' : 'rojo'}">{ok ? 'Aplicada' : 'Pendiente'}</span></li>
      {/each}
    </ul>
  {:else if kind === 'psicologia'}
    {@render titulo('Seis sesiones', 'Ánimo que reporta el paciente, de 0 a 10')}
    <svg viewBox="0 0 380 150" class="mt-4 w-full" fill="none" stroke="currentColor" aria-hidden="true">
      {#each [0, 5, 10] as v}<path d="M34 {yS(v)}H360" stroke-width="0.6" opacity="0.35" /><text x="24" y={yS(v) + 4} text-anchor="end" font-size="12" fill="currentColor" stroke="none" opacity="0.75">{v}</text>{/each}
      <path d="M{xS(0)} {yS(0)}{animo.map((v, i) => `L${xS(i)} ${yS(v)}`).join('')}L{xS(5)} {yS(0)}Z" fill="url(#ra-tinta)" stroke="none" opacity="0.28" />
      <g class="azul"><path d={animo.map((v, i) => `${i ? 'L' : 'M'}${xS(i)} ${yS(v)}`).join('')} stroke-width="2.6" stroke-linejoin="round" />{#each animo as v, i}<circle cx={xS(i)} cy={yS(v)} r="4.500" fill="currentColor" stroke="none" />{/each}</g>
      {#each animo as _, i}<text x={xS(i)} y="146" text-anchor="middle" font-size="12" fill="currentColor" stroke="none" opacity="0.75">{i + 1}</text>{/each}
    </svg>
    <div class="mt-4 border-t border-ink/15 pt-4">
      <p class="flex items-center gap-2 text-[15px] font-medium"><svg viewBox="0 0 24 24" class="h-4 w-4 flex-none" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="5" y="11" width="14" height="9" rx="1" /><path d="M8 11V8a4 4 0 0 1 8 0v3" /></svg><span>Nota privada · solo tú puedes leerla</span></p>
      <svg viewBox="0 0 380 46" class="mt-3 w-full" aria-hidden="true"><rect y="2" width="372" height="13" fill="url(#ra-tinta)" /><rect y="26" width="248" height="13" fill="url(#ra-tinta)" /></svg>
    </div>
    <div class="mt-4 border-t border-ink/15 pt-2">
      <svg viewBox="0 0 220 62" class="azul h-16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 44C20 10 34 4 34 16C34 30 16 50 24 50C34 50 40 26 48 28C54 30 42 48 50 48C60 48 62 28 70 28C76 28 66 48 74 48C84 48 92 8 100 8C106 8 88 48 96 48C106 48 110 30 118 30C126 30 116 48 126 48C140 48 146 26 158 34C166 42 178 44 208 32M20 56C70 50 130 52 176 54" /></svg>
      <p class="border-t border-ink/50 pt-1.5 text-[14px] text-ink-soft">Consentimiento firmado en pantalla</p>
    </div>
  {:else}
    {@render titulo('Zonas de dolor', 'Esquema corporal')}
    <div class="mt-5 grid items-center gap-7 sm:grid-cols-[1.15fr_1fr]">
      <svg viewBox="0 0 250 312" class="mx-auto h-[19rem] max-w-full sm:h-[21rem]" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        {#each [[0, frente, 'Frente'], [130, espalda, 'Espalda']] as [x, det, t]}
          <g transform="translate({x} 2)">
            {#each ['', 'translate(120 0) scale(-1 1)'] as tr}<g transform={tr || undefined}><path d={String(cuerpo)} /><path d={String(det)} stroke-width="0.8" opacity="0.6" /></g>{/each}
            <text x="60" y="307" text-anchor="middle" font-size="13" fill="currentColor" stroke="none" opacity="0.8">{t}</text>
          </g>
        {/each}
        <g class="rojo" stroke="currentColor">
          <ellipse cx="73" cy="208" rx="13" ry="14" fill="url(#ra-rojo)" />
          <ellipse cx="190" cy="126" rx="22" ry="14" fill="url(#ra-rojo)" />
        </g>
      </svg>
      <div>
        {#each [['Zona lumbar', 6, 3], ['Rodilla', 4, 2]] as [z, antes, hoy]}
          <div class="border-t border-ink/15 py-4">
            <p class="text-[15px] font-medium">{z}</p>
            <svg viewBox="-8 0 216 44" class="mt-2 w-full" fill="none" stroke="currentColor" aria-hidden="true">
              <path d="M0 22H200" stroke-width="1" />
              {#each Array(11) as _, i}<path d="M{i * 20} {i % 5 ? 18 : 14}V22" stroke-width="1" />{/each}
              <path d="M{Number(antes) * 20} 22H{Number(hoy) * 20}" class="azul" stroke-width="4" />
              <circle cx={Number(antes) * 20} cy="22" r="6" fill="rgb(var(--l-panel))" stroke-width="1.5" />
              <circle cx={Number(hoy) * 20} cy="22" r="6.500" class="azul" fill="currentColor" stroke="none" />
              <g font-size="12" fill="currentColor" stroke="none" text-anchor="middle"><text x={Number(antes) * 20} y="42">{antes}</text><text x={Number(hoy) * 20} y="42" font-weight="700">{hoy}</text></g>
            </svg>
          </div>
        {/each}
        <ul class="flex flex-wrap gap-x-5 gap-y-1 text-[14px] text-ink-soft">
          <li class="flex items-center gap-2"><i class="h-3 w-3 rounded-full border-[1.5px] border-ink"></i><span>Visita anterior</span></li>
          <li class="flex items-center gap-2"><i class="azul h-3 w-3 rounded-full bg-current"></i><span>Hoy</span></li>
        </ul>
      </div>
    </div>
    <p class="mt-5 border-t border-ink/15 pt-3 text-[15px] text-ink-soft">Plan de 8 sesiones · 3 completadas</p>
  {/if}
</div>

<style>
  .azul {
    color: rgb(var(--l-lapiz-azul));
  }
  .rojo {
    color: rgb(var(--l-lapiz-rojo));
  }
</style>
