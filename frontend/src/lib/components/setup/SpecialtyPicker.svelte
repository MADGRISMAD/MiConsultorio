<script lang="ts">
  import { CLINIC_KIND_KEYS, CLINIC_KINDS, type ClinicKind } from '$lib/types';
  import Icon from '../ui/Icon.svelte';

  interface Props {
    kind: ClinicKind;
    specialties: ClinicKind[];
  }
  let { kind = $bindable(), specialties = $bindable() }: Props = $props();

  function pick(k: ClinicKind) {
    kind = k;
    specialties = specialties.filter((s) => s !== k); // the main kind is not repeated
  }
  function toggle(k: ClinicKind) {
    specialties = specialties.includes(k) ? specialties.filter((s) => s !== k) : [...specialties, k];
  }
</script>

<fieldset>
  <legend class="label">¿Qué tipo de consultorio es?</legend>
  <p class="hint mb-3 !mt-0">Elige el principal. Lo usamos para ajustar la experiencia a tu especialidad.</p>
  <div class="grid grid-cols-1 gap-2 min-[440px]:grid-cols-2 sm:grid-cols-3" role="radiogroup" aria-label="Tipo de consultorio">
    {#each CLINIC_KIND_KEYS as k}
      {@const on = kind === k}
      <button
        type="button"
        role="radio"
        aria-checked={on}
        class="flex min-h-16 items-center gap-3 rounded-xl px-3.5 py-2.5 text-left ring-inset transition-colors {on ? 'bg-app-primary/8 ring-2 ring-app-primary' : 'ring-1 ring-app-ink/20 hover:bg-app-surface'}"
        onclick={() => pick(k)}
      >
        <Icon name={CLINIC_KINDS[k].icon} size={21} class="flex-none {on ? 'text-app-primary' : 'text-app-muted'}" />
        <span class="min-w-0">
          <strong class="block text-sm font-semibold">{CLINIC_KINDS[k].label}</strong>
          <small class="block text-xs text-app-muted">{CLINIC_KINDS[k].hint}</small>
        </span>
      </button>
    {/each}
  </div>
</fieldset>

<fieldset class="mt-8">
  <legend class="label">¿Atienden otras especialidades? <span class="font-normal text-app-muted">(opcional)</span></legend>
  <div class="flex flex-wrap gap-2">
    {#each CLINIC_KIND_KEYS.filter((k) => k !== kind) as k}
      {@const on = specialties.includes(k)}
      <button
        type="button"
        aria-pressed={on}
        class="inline-flex items-center gap-1.5 min-h-10 rounded-xl px-3.5 text-sm font-medium ring-inset transition-colors {on ? 'bg-app-primary/8 text-app-ink ring-2 ring-app-primary' : 'text-app-muted ring-1 ring-app-ink/20 hover:bg-app-surface hover:text-app-ink'}"
        onclick={() => toggle(k)}
      >
        {#if on}<Icon name="check" size={14} stroke={2.6} />{/if}{CLINIC_KINDS[k].label}
      </button>
    {/each}
  </div>
</fieldset>
