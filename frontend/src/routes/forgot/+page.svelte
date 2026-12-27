<script lang="ts">
  import OpError from '$lib/components/ui/OpError.svelte';
  import { api, ApiError } from '$lib/api';
  import { Op } from '$lib/op.svelte';
  import AuthLayout from '$lib/components/AuthLayout.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';

  let identifier = $state('');
  let sent = $state(false);
  let noMail = $state(false);
  const op = new Op();

  // Shown when the server has no e-mail configured.
  const steps = [
    'Pídele a un administrador de tu consultorio que entre a Equipo.',
    'Que abra el menú de tu cuenta y elija «Cambiar contraseña» para escribir una nueva.',
    'Entra con la contraseña nueva y cámbiala cuando quieras.'
  ];

  async function submit(e: SubmitEvent) {
    e.preventDefault();
    if (!identifier.trim()) return op.fail('Escribe tu correo o tu usuario.');
    try {
      await op.run(async () => {
        try {
          await api.forgotPassword(identifier.trim());
          sent = true;
        } catch (err) {
          if (err instanceof ApiError && err.code === 'NOT_CONFIGURED') {
            noMail = true;
            return;
          }
          throw err;
        }
      });
    } catch {
      /* Op shows the error */
    }
  }
</script>

<svelte:head><title>Recuperar contraseña · Caresia</title></svelte:head>

<AuthLayout lamina="rehabilitacion">
    <h1 class="display text-[2.25rem] leading-[1.05] sm:text-[2.5rem]">{sent ? 'Revisa tu correo' : 'Recupera tu contraseña'}</h1>

    {#if sent}
      <p class="mt-3 text-[15px] leading-relaxed text-app-muted" role="status">Si esa cuenta existe y tiene un correo registrado, te enviamos un enlace para elegir una contraseña nueva. Vale 1 hora. Si no llega, revisa la carpeta de spam.</p>
      <a href="/login" class="btn-primary btn-lg mt-7">Volver al login</a>
    {:else if noMail}
      <p class="mt-3 text-[15px] text-app-muted">El envío de enlaces por correo no está disponible en este momento. Mientras tanto, restablecerla es muy sencillo:</p>
      <ol class="mt-6 divide-y divide-app-ink/12 border-y border-app-ink/12 text-[15px]">
        {#each steps as step, i}
          <li class="flex items-start gap-4 py-3.5">
            <span class="cifra text-app-primary">{i + 1}</span>
            <span>{step}</span>
          </li>
        {/each}
      </ol>
      <p class="mt-5 flex items-start gap-2 text-xs text-app-muted"><Icon name="info" size={16} class="mt-px flex-none" />¿Eres el único administrador? Contacta al soporte de Caresia para recuperar el acceso.</p>
      <a href="/login" class="btn-primary btn-lg mt-7">Volver al login</a>
    {:else}
      <p class="mt-3 text-[15px] text-app-muted">Escribe tu correo o tu usuario y te enviamos un enlace para elegir una contraseña nueva.</p>
      <form class="mt-7 grid gap-5" novalidate onsubmit={submit}>
        <OpError op={op} />
        <div>
          <label class="label" for="fg-id">Correo o usuario</label>
          <input id="fg-id" class="field min-h-12" type="text" bind:value={identifier} placeholder="tu@correo.com o tu_usuario" autocomplete="username" autocapitalize="none" spellcheck="false" />
        </div>
        <button type="submit" class="btn-primary btn-lg" disabled={op.phase === 'loading'}>{#if op.phase === 'loading'}<span class="spin"></span>Enviando…{:else}Enviarme el enlace{/if}</button>
      </form>
      <a href="/login" class="mt-6 inline-flex min-h-11 items-center gap-2 text-[15px] font-medium text-app-muted hover:text-app-ink"><Icon name="arrow-left" size={17} />Volver al login</a>
    {/if}
</AuthLayout>
