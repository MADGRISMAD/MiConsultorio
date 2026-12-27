<script lang="ts">
  import { onMount } from 'svelte';
  import Icon from '$lib/components/ui/Icon.svelte';
  import { i18n, LOCALES, t } from '$lib/i18n/index.svelte';
  import { theme } from '$lib/theme.svelte';
  import ButtonLabel from './ButtonLabel.svelte';
  import Wordmark from './Wordmark.svelte';
  import { loginPath, registerHref } from './data';
  import { btn, EASE, onFrame } from './motion';

  // Solo lo básico; el resto de secciones (todo incluido, especialidades, seguridad, preguntas) se descubre con scroll y desde el pie.
  /** home="/" cuando el menú se usa fuera de la portada (páginas legales): las anclas apuntan a la portada. */
  let { home = '', lang = false }: { home?: string; lang?: boolean } = $props();
  const links = $derived([
    [`${home}#funciones`, 'Funciones'],
    [`${home}#especialidades`, 'Especialidades'],
    [`${home}#precios`, 'Precios'],
    ['/blog', 'Blog']
  ]);
  const mobileLinks = $derived([...links, [loginPath, 'Iniciar sesión']]);

  let hidden = $state(false);
  let solid = $state(false);
  let open = $state(false);

  onMount(() => {
    let prevY = scrollY;
    const stop = onFrame(() => {
      const y = scrollY;
      solid = y > 40;
      hidden = y > 400 && y > prevY && !open;
      prevY = y;
    });
    return stop;
  });

  $effect(() => {
    document.documentElement.style.overflow = open ? 'hidden' : '';
    return () => {
      document.documentElement.style.overflow = '';
    };
  });
</script>

<header class="fixed inset-x-0 top-0 z-50 border-b transition-[transform,background-color,border-color] duration-500 {solid ? 'border-ink/15 bg-paper' : 'border-transparent'}" style="transform: translateY({hidden ? -100 : 0}px); transition-timing-function: {EASE}">
  <nav
    class="mx-auto flex h-[4.5rem] max-w-[1360px] items-center justify-between px-5 sm:px-8"
  >
    <div class="flex items-center">
      <a href={home ? '/' : '#inicio'} aria-label="Caresia, inicio" class="rounded-lg focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-signal">
        <Wordmark />
      </a>
      <div class="ml-5 hidden items-center lg:flex">
        {#each links as [href, label]}
          <a {href} class="group relative px-3.5 py-2 text-[16px] text-ink-soft transition-colors hover:text-ink">
            {label}
            <span class="absolute inset-x-3.5 bottom-1 h-px origin-right scale-x-0 bg-ink transition-transform duration-500 ease-out-strong group-hover:origin-left group-hover:scale-x-100"></span>
          </a>
        {/each}
      </div>
    </div>
    <div class="flex items-center gap-1.5">
      {#if lang}
        <div class="mr-1 inline-flex rounded-full p-0.5 text-xs ring-1 ring-ink/20" role="group" aria-label={t('lang.label')}>
          {#each LOCALES as l (l.code)}
            <button
              type="button"
              lang={l.code === 'en' ? 'en' : 'es'}
              aria-pressed={i18n.locale === l.code}
              aria-label={l.label}
              onclick={() => i18n.set(l.code)}
              class="min-h-8 min-w-9 rounded-full px-2.5 font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-signal {i18n.locale === l.code ? 'bg-ink text-paper' : 'text-ink-soft hover:text-ink'}">{l.short}</button
            >
          {/each}
        </div>
      {/if}
      <button
        type="button"
        class="grid h-10 w-10 place-items-center rounded-full text-ink-soft transition-colors hover:bg-ink/5 hover:text-ink focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-signal"
        title={theme.mode === 'dark' ? 'Tema claro' : 'Tema oscuro'}
        aria-label={theme.mode === 'dark' ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro'}
        onclick={() => theme.toggle()}
      >
        <Icon name={theme.mode === 'dark' ? 'sun' : 'moon'} size={20} />
      </button>
      <a href={loginPath} class="hidden px-3 text-[15px] font-medium text-ink-soft hover:text-ink sm:block">Entrar</a>
      <a href={registerHref} class="{btn} max-sm:hidden h-11 bg-ink px-5 text-sm text-paper hover:bg-signal">
        <ButtonLabel>Probar gratis</ButtonLabel>
      </a>
      <button
        type="button"
        aria-label={open ? 'Cerrar menú' : 'Abrir menú'}
        aria-expanded={open}
        aria-controls="mobile-menu"
        onclick={() => (open = !open)}
        class="relative grid h-10 w-10 place-items-center rounded-full lg:hidden"
      >
        <span class="absolute h-[1.5px] w-5 bg-ink transition-transform duration-300 {open ? 'rotate-45' : '-translate-y-1'}"></span>
        <span class="absolute h-[1.5px] w-5 bg-ink transition-transform duration-300 {open ? '-rotate-45' : 'translate-y-1'}"></span>
      </button>
    </div>
  </nav>
</header>

<!-- Mobile menu: wipes down from the top -->
<div
  id="mobile-menu"
  inert={!open}
  class="fixed inset-0 z-40 flex flex-col justify-end bg-paper px-6 pb-12 pt-24 lg:hidden"
  style="clip-path: inset(0 0 {open ? 0 : 100}% 0); transition: clip-path 0.7s {EASE}; visibility: {open ? 'visible' : 'hidden'}; transition-property: clip-path, visibility; transition-duration: 0.7s, 0s; transition-delay: 0s, {open ? 0 : 0.7}s"
>
  <ul class="space-y-1">
    {#each mobileLinks as [href, label], i}
      <li class="overflow-hidden">
        <a
          {href}
          onclick={() => (open = false)}
          class="block font-display text-5xl leading-[1.2] text-ink"
          style="transform: translateY({open ? 0 : 100}%); transition: transform 0.8s {EASE} {open ? 0.15 + i * 0.06 : 0}s">{label}</a
        >
      </li>
    {/each}
  </ul>
  </div>
