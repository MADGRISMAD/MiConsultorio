<script lang="ts">
  import { page } from '$app/state';

  /** Catálogo groups two screens: what is sold (servicios y precios) and what is in stock (inventario). */
  const links = [
    { href: '/pos/servicios', label: 'Servicios y precios' },
    { href: '/pos/inventario', label: 'Inventario' }
  ];
</script>

<nav class="mb-6 inline-flex rounded-xl bg-app-ink/6 p-0.5" aria-label="Catálogo">
  {#each links as l (l.href)}
    <a href={l.href} class="inline-flex min-h-9 items-center rounded-[6px] px-4 text-sm font-medium {page.url.pathname === l.href ? 'bg-app-panel text-app-ink ring-1 ring-app-ink/14' : 'text-app-muted hover:text-app-ink'}" aria-current={page.url.pathname === l.href ? 'page' : undefined}>{l.label}</a>
  {/each}
</nav>
