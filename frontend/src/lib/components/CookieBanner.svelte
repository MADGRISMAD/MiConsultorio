<script lang="ts">
  import { session } from '$lib/session.svelte';
  import { onMount } from 'svelte';
  import { fly } from 'svelte/transition';
  import { cubicOut } from 'svelte/easing';
  import { page } from '$app/state';
  import { PUBLIC_PATHS, cookieConsent } from '$lib/cookies.svelte';

  let ready = $state(false);
  const isPublic = $derived(PUBLIC_PATHS.includes(page.url.pathname) || page.url.pathname.startsWith('/blog/'));

  onMount(() => {
    cookieConsent.init();
    ready = true;
  });

  const reduce = () => typeof matchMedia !== 'undefined' && matchMedia('(prefers-reduced-motion: reduce)').matches;
</script>

{#if ready && session.status === 'anonymous' && cookieConsent.open && (isPublic || cookieConsent.manual)}
  <div
    role="dialog"
    aria-labelledby="cookies-title"
    aria-describedby="cookies-text"
    class="fixed inset-x-3 bottom-3 z-[80] sm:inset-x-auto sm:bottom-5 sm:left-5 sm:max-w-[25rem]"
    transition:fly={{ y: reduce() ? 0 : 24, duration: 500, easing: cubicOut }}
  >
    <div class="rounded-lg bg-ink p-4 font-body text-paper antialiased shadow-[0_16px_40px_-12px_rgba(6,18,31,0.5)] ring-1 ring-paper/15 sm:p-5">
      <p id="cookies-title" class="font-semibold">Cookies en este sitio</p>
      <p id="cookies-text" class="mt-1.5 text-[14px] leading-relaxed text-paper/80">
            Con tu permiso usamos cookies de Google Analytics para medir visitas a las páginas públicas. Nunca se cargan dentro de la plataforma ni reciben datos de pacientes.
            <a href="/privacidad#cookies" class="whitespace-nowrap text-paper underline decoration-paper/40 underline-offset-4 hover:decoration-paper">Más información</a>
          </p>
      <div class="mt-4 grid grid-cols-2 gap-2">
        <button
          type="button"
          onclick={() => cookieConsent.reject()}
          class="h-11 rounded-md text-[14px] font-semibold text-paper ring-1 ring-inset ring-paper/40 transition-colors hover:bg-paper/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-signal"
        >
          Rechazar
        </button>
        <button
          type="button"
          onclick={() => cookieConsent.accept()}
          class="h-11 rounded-md bg-paper text-[14px] font-semibold text-ink transition-colors hover:bg-paper/90 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-paper"
        >
          Aceptar
        </button>
      </div>
    </div>
  </div>
{/if}
