<script lang="ts">
  import { page } from '$app/state';
  import { session } from '$lib/session.svelte';

  export interface Tab {
    label: string;
    href: string;
    /** any one of these permissions shows the tab; omitted: everyone who got here */
    perms?: string[];
    /** other paths that mark the tab as current */
    also?: string[];
    /** only for plans that include cobros (Crecimiento and Pro) */
    cobros?: boolean;
  }
  let { tabs, label = 'Secciones' }: { tabs: Tab[]; label?: string } = $props();

  const shown = $derived(tabs.filter((t) => (!t.perms || t.perms.some((p) => session.has(p))) && (!t.cobros || session.cobros)));
  const current = (t: Tab) => [t.href, ...(t.also ?? [])].some((h) => page.url.pathname === h || page.url.pathname.startsWith(h + '/'));
</script>

{#if shown.length > 1}
  <nav class="-mx-4 mb-7 flex gap-6 overflow-x-auto px-4 shadow-[inset_0_-1px_0_rgb(var(--app-ink)/0.14)] sm:mx-0 sm:px-0" aria-label={label}>
    {#each shown as t (t.href)}
      <a href={t.href} aria-current={current(t) ? 'page' : undefined}
        class="whitespace-nowrap pb-3 pt-1 text-[15px] font-medium transition-colors focus-visible:-outline-offset-2 {current(t) ? 'text-app-ink shadow-[inset_0_-2px_0_rgb(var(--app-primary))]' : 'text-app-muted hover:text-app-ink'}">{t.label}</a>
    {/each}
  </nav>
{/if}
