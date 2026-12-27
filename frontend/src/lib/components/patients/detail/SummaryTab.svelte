<script lang="ts">
  import { patientAge } from '$lib/format';
  import { isRehab, type Encounter, type Patient, type PatientSchema } from '$lib/types';
  import ConsultSummaryCard from './ConsultSummaryCard.svelte';
  import Evolution from './Evolution.svelte';
  import AiAssistCard from './AiAssistCard.svelte';
  import RehabAdviceCard from './RehabAdviceCard.svelte';
  import OwnerCard from './OwnerCard.svelte';
  import { measureRows, show } from './util';

  interface Props {
    patient: Patient;
    schema: PatientSchema;
    encounters: Encounter[];
    /** something was created from this tab (a budget), so the counters of the other tabs must be refreshed */
    onchanged?: () => void;
  }
  let { patient: p, schema, encounters, onchanged }: Props = $props();
  const animal = $derived(p.subject === 'animal');

  const dateOf = (iso: string | null) => (iso ? new Date(`${iso.slice(0, 10)}T12:00:00`).toLocaleDateString('es-MX', { day: 'numeric', month: 'long', year: 'numeric' }) : '');

  const general = $derived(
    [
      ['Sexo', p.sex],
      ['Fecha de nacimiento', dateOf(p.birth_date)],
      ['Edad', patientAge(p)],
      ...(animal ? [] : [['CURP', p.curp]]),
      ['Domicilio', p.address]
    ].filter(([, v]) => v)
  );
  const contact = $derived([['Teléfono', p.phone], ['Correo', p.email]].filter(([, v]) => v));
  const guardian = $derived(
    [
      [animal ? 'Propietario' : 'Responsable / tutor', p.guardian_name],
      ['Parentesco', p.guardian_relation],
      ['Teléfono', p.guardian_phone],
      ['Correo', p.guardian_email]
    ].filter(([, v]) => v)
  );

  const groups = $derived.by(() => {
    const out: { name: string; rows: { label: string; value: string; multi: boolean }[] }[] = [];
    for (const f of schema.profile[p.subject] ?? []) {
      const v = show(f, p.profile);
      if (!v) continue;
      let g = out.find((x) => x.name === f.group);
      if (!g) out.push((g = { name: f.group, rows: [] }));
      g.rows.push({ label: f.label, value: v, multi: f.type === 'multiselect' });
      (g.rows[g.rows.length - 1] as { raw?: string[] }).raw = Array.isArray(p.profile?.[f.key]) ? (p.profile[f.key] as string[]) : undefined;
    }
    return out;
  });

  const last = $derived(
    [...encounters].filter((e) => !e.hidden && Object.keys(e.measures ?? {}).length).sort((a, b) => b.occurred_at.localeCompare(a.occurred_at))[0]
  );
  const signs = $derived(last ? measureRows((schema.measures_all ?? schema.measures)[p.subject] ?? [], last.measures) : []);
</script>

{#snippet list(rows: string[][])}
  <dl class="grid gap-x-6 gap-y-3 sm:grid-cols-2">
    {#each rows as [k, v]}<div class="min-w-0"><dt class="text-[13px] text-app-muted">{k}</dt><dd class="mt-0.5 break-words text-[15px] font-medium">{v}</dd></div>{/each}
  </dl>
{/snippet}

<div class="space-y-6">
  {#if animal}<OwnerCard patientId={p.id} />{/if}
  {#if signs.length}
    <section aria-label="Últimos signos">
      <p class="section-title">Últimos signos · {new Date(last!.occurred_at).toLocaleDateString('es-MX', { day: 'numeric', month: 'short', year: 'numeric' })}</p>
      <dl class="mt-3 flex flex-wrap gap-x-10 gap-y-4 border-y border-app-ink/14 py-4">
        {#each signs as r}<div><dt class="text-[13px] text-app-muted">{r.label}</dt><dd class="cifra mt-0.5 text-xl">{r.value}</dd></div>{/each}
      </dl>
    </section>
  {/if}

  <Evolution patient={p} {encounters} />

  <div class="grid gap-x-12 gap-y-8 pt-2 lg:grid-cols-2">
    <section>
      <h2 class="display mb-4 border-b border-app-ink/14 pb-2.5 text-2xl">Datos generales</h2>
      {#if general.length}{@render list(general)}{:else}<p class="text-sm text-app-muted">Sin datos capturados.</p>{/if}
    </section>
    <section>
      <h2 class="display mb-4 border-b border-app-ink/14 pb-2.5 text-2xl">Contacto{guardian.length ? ' y responsable' : ''}</h2>
      {#if contact.length}{@render list(contact)}{:else}<p class="text-sm text-app-muted">Sin contacto registrado.</p>{/if}
      {#if guardian.length}
        <p class="section-title mb-3 mt-5">{animal ? 'Propietario' : 'Responsable'}</p>
        {@render list(guardian)}
      {/if}
    </section>
  </div>

  {#each groups as g (g.name)}
    <section>
      <h2 class="display mb-4 border-b border-app-ink/14 pb-2.5 text-2xl">{g.name}</h2>
      <dl class="grid gap-x-6 gap-y-4 sm:grid-cols-2">
        {#each g.rows as r}
          {@const raw = (r as { raw?: string[] }).raw}
          <div class="min-w-0 {r.multi ? 'sm:col-span-2' : ''}">
            <dt class="text-[13px] text-app-muted">{r.label}</dt>
            <dd class="mt-0.5 break-words text-[15px] font-medium whitespace-pre-line">
              {#if raw}<span class="flex flex-wrap gap-1.5">{#each raw as o}<span class="badge">{o}</span>{/each}</span>{:else}{r.value}{/if}
            </dd>
          </div>
        {/each}
      </dl>
    </section>
  {/each}
  <div class="divide-y divide-app-ink/12 border-y border-app-ink/14 empty:hidden">
    <ConsultSummaryCard patientId={p.id} hasNotes={encounters.some((e) => !e.hidden && !e.private)} />
    <AiAssistCard patient={p} oncreated={onchanged} />
    {#if !animal && isRehab(schema.kinds)}
      <RehabAdviceCard patientId={p.id} sessions={encounters.filter((e) => !e.hidden && !e.private).length} />
    {/if}
  </div>
</div>
