<script lang="ts">
  // Hoja del día por profesional. Horas en decimal; H = alto de una hora en rem.
  const H = 5.25;
  const INICIO = 9;
  const horas = [9, 10, 11, 12];
  type Cita = { de: number; a: number; que: string; quien: string; estado: 'atendida' | 'consulta' | 'agendada' };
  const agenda: { nombre: string; area: string; citas: Cita[] }[] = [
    {
      nombre: 'Dra. Ana Ruiz',
      area: 'Odontología',
      citas: [
        { de: 9, a: 9.75, que: 'Limpieza dental', quien: 'Mariana López', estado: 'atendida' },
        { de: 10, a: 11.5, que: 'Endodoncia · 2.ª sesión', quien: 'Carlos Vega', estado: 'consulta' },
        { de: 12, a: 12.75, que: 'Ajuste de ortodoncia', quien: 'Diego Hernández', estado: 'agendada' }
      ]
    },
    {
      nombre: 'Dr. Luis Paredes',
      area: 'Medicina general',
      citas: [
        { de: 9.25, a: 10, que: 'Control de presión', quien: 'Jorge Medina', estado: 'atendida' },
        { de: 10.75, a: 11.5, que: 'Consulta general', quien: 'Sofía Ramírez', estado: 'agendada' },
        { de: 11.75, a: 12.5, que: 'Certificado médico', quien: 'Elena Torres', estado: 'agendada' }
      ]
    }
  ];
  const y = (h: number) => (h - INICIO) * H;
  const borde = { atendida: 'border-ink/25', consulta: 'azul border-2 border-current', agendada: 'border-ink/60' };
</script>

<div class="text-ink">
  <p class="font-display text-2xl leading-tight tracking-[-0.01em]">Agenda de hoy</p>
  <p class="text-[15px] text-ink-soft">Dos profesionales, sin empalmes</p>
  <div class="mt-5 grid grid-cols-[2.75rem_1fr_1fr] gap-x-2 sm:grid-cols-[3.5rem_1fr_1fr] sm:gap-x-4">
    <span></span>
    {#each agenda as p}<div class="pb-3 text-[15px] leading-snug"><p class="font-semibold">{p.nombre}</p><p class="text-ink-soft">{p.area}</p></div>{/each}
  </div>
  <div class="relative grid grid-cols-[2.75rem_1fr_1fr] gap-x-2 sm:grid-cols-[3.5rem_1fr_1fr] sm:gap-x-4" style="height: {horas.length * H}rem">
    {#each horas as h}<div class="absolute inset-x-0 border-t border-ink/15" style="top: {y(h)}rem"><span class="absolute top-1 text-[14px] tabular-nums text-ink-soft">{h}:00</span></div>{/each}
    <div class="rojo pointer-events-none absolute inset-x-0 border-t-2 border-current" style="top: {y(10.6)}rem"><span class="absolute -top-[1.35rem] left-0 text-[14px] font-semibold tabular-nums">10:36</span><i class="absolute -top-[5px] left-[2.35rem] h-2 w-2 rounded-full bg-current sm:left-[3rem]"></i></div>
    <span></span>
    {#each agenda as p}
      <div class="relative">
        {#each p.citas as c}
          <div class="absolute inset-x-0 overflow-hidden rounded-md border bg-panel {borde[c.estado]}" style="top: calc({y(c.de)}rem + 3px); height: calc({(c.a - c.de) * H}rem - 6px)">
            {#if c.estado === 'atendida'}<svg class="absolute inset-y-0 left-0 h-full w-2.5" aria-hidden="true"><rect width="10" height="400" fill="url(#ra-azul)" /></svg>{/if}
            <div class="py-1.5 pr-1.5 text-[13px] leading-[1.25] text-ink sm:text-[15px] {c.estado === 'atendida' ? 'pl-4' : 'pl-2.5'}">
              <p class="font-medium">{c.que}</p>
              <p class="hidden text-ink-soft sm:block">{c.quien}</p>
              {#if c.estado === 'consulta'}<p class="azul mt-1 font-medium">En consulta</p>{/if}
            </div>
          </div>
        {/each}
      </div>
    {/each}
  </div>
  <ul class="mt-3 flex flex-wrap gap-x-5 gap-y-1 border-t border-ink/15 pt-3 text-[14px] text-ink-soft">
    <li class="flex items-center gap-2"><svg class="h-3.5 w-3.5" aria-hidden="true"><rect width="14" height="14" fill="url(#ra-azul)" /></svg><span>Atendida</span></li>
    <li class="flex items-center gap-2"><i class="azul h-3.5 w-3.5 rounded-sm border-2 border-current"></i><span>En consulta</span></li>
    <li class="flex items-center gap-2"><i class="h-3.5 w-3.5 rounded-sm border border-ink/60"></i><span>Agendada</span></li>
  </ul>
</div>
