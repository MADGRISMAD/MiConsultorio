<script lang="ts">
  import type { Snippet } from 'svelte';
  import { theme } from '$lib/theme.svelte';
  import Lamina from '$lib/landing/Lamina.svelte';
  import Brand from './ui/Brand.svelte';
  import Icon from './ui/Icon.svelte';

  /** Cada pantalla de acceso lleva su lámina. `escena` llena el lado completo; las anatómicas van enteras sobre el margen. */
  const LAMINAS = {
    escena: { w: 1000, h: 1223, pie: 'René Laënnec ausculta a un paciente, 1816' },
    medico: { w: 760, h: 1212, pie: 'Corazón disecado, vista posterior' },
    rehabilitacion: { w: 560, h: 1332, pie: 'Columna, tórax y pelvis' },
    'mano-hueso': { w: 640, h: 1161, pie: 'Huesos de la mano' }
  };

  let { lamina = 'escena', wide = false, children }: { lamina?: keyof typeof LAMINAS; wide?: boolean; children: Snippet } = $props();
  const l = $derived(LAMINAS[lamina]);

  $effect(() => theme.init());
</script>

<div class="app fixed inset-0 overflow-y-auto md:grid md:grid-cols-[minmax(0,0.8fr)_minmax(0,1.2fr)] {wide ? 'lg:grid-cols-[minmax(0,0.85fr)_minmax(0,1.15fr)]' : 'lg:grid-cols-2'}" data-theme={theme.mode}>
  <aside class="relative h-32 overflow-hidden bg-app-surface md:sticky md:top-0 md:h-dvh">
    {#if lamina === 'escena'}
      <Lamina n="escena" w={l.w} h={l.h} modo="carga" prioridad class="h-full w-full object-cover object-[50%_54%] md:object-[42%_50%] dark:opacity-70" />
    {:else}
      <Lamina n={lamina} w={l.w} h={l.h} modo="carga" prioridad class="mx-auto h-full w-full object-cover object-[50%_24%] md:object-contain md:p-10 md:pb-20 lg:p-14 lg:pb-24" />
    {/if}
    <p class="absolute bottom-0 left-0 hidden bg-app-panel px-4 py-2.5 text-[13px] text-app-muted md:block">{l.pie}</p>
  </aside>

  <main class="flex flex-col px-5 pb-6 pt-5 sm:px-10 md:min-h-dvh md:pt-7">
    <div class="flex items-center justify-between">
      <a href="/" class="inline-flex" aria-label="Caresia, ir al inicio"><Brand size={30} class="text-base" /></a>
      <button
        type="button"
        class="icon-btn -mr-2"
        title={theme.mode === 'dark' ? 'Tema claro' : 'Tema oscuro'}
        aria-label={theme.mode === 'dark' ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro'}
        onclick={() => theme.toggle()}
      >
        <Icon name={theme.mode === 'dark' ? 'sun' : 'moon'} size={20} />
      </button>
    </div>
    <div class="page-in m-auto w-full py-8 {wide ? 'max-w-[36rem]' : 'max-w-[25rem]'}">
      {@render children()}
    </div>
    <p class="flex justify-center gap-5 text-[13px] text-app-muted">
      <a href="/terminos" class="py-1 hover:text-app-ink hover:underline">Términos</a><a href="/privacidad" class="py-1 hover:text-app-ink hover:underline">Aviso de privacidad</a>
    </p>
  </main>
</div>
