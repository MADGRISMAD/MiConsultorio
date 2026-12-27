<script lang="ts">
  import Alert from '$lib/components/ui/Alert.svelte';
  import { goto } from '$app/navigation';
  import { session } from '$lib/session.svelte';
  import { Op } from '$lib/op.svelte';
  import AuthLayout from '$lib/components/AuthLayout.svelte';
  import Spinner from '$lib/components/Spinner.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';
  import { securityApi } from '$lib/api/security';

  let identifier = $state('');
  let password = $state('');
  let showPass = $state(false);
  let capsOn = $state(false);
  let missing = $state({ identifier: false, password: false });
  let idEl = $state<HTMLInputElement>();
  const op = new Op();

  // second step (two-step verification): the server answers a correct password with a short-lived challenge
  let challenge = $state('');
  let code = $state('');
  let useRecovery = $state(false);
  let codeEl = $state<HTMLInputElement>();
  $effect(() => {
    if (challenge) codeEl?.focus();
  });

  $effect(() => {
    if (session.status === 'authenticated') goto(session.home, { replaceState: true });
  });
  $effect(() => idEl?.focus());

  const caps = (e: KeyboardEvent) => (capsOn = e.getModifierState?.('CapsLock') ?? false);

  async function submit(e: SubmitEvent) {
    e.preventDefault();
    missing = { identifier: !identifier.trim(), password: !password };
    if (missing.identifier || missing.password) {
      op.fail('Escribe tu correo o usuario y tu contraseña.');
      return;
    }
    const ok = await op.run(async () => {
      const r = await securityApi.login(identifier.trim(), password);
      if (r.needs_2fa) {
        challenge = r.challenge;
        return;
      }
      session.clinic = null;
      session.setUser(r.session);
    });
    if (!ok || challenge) password = '';
  }

  async function submitCode(e: SubmitEvent) {
    e.preventDefault();
    if (!code.trim()) return op.fail(useRecovery ? 'Escribe un código de recuperación.' : 'Escribe el código de 6 dígitos de tu app.');
    const ok = await op.run(async () => {
      const r = await securityApi.login2fa(challenge, code.trim(), useRecovery);
      session.clinic = null;
      session.setUser(r.session);
    });
    if (!ok) code = '';
  }

  function backToPassword() {
    challenge = code = '';
    useRecovery = false;
    op.reset();
  }
</script>

<svelte:head><title>Iniciar sesión · Caresia</title></svelte:head>

{#if session.status === 'loading'}
  <Spinner />
{:else}
  <AuthLayout>
    {#if challenge}
      <form class="grid gap-4" novalidate onsubmit={submitCode}>
        <h1 class="display text-[2.25rem] leading-[1.05]">Verificación en dos pasos</h1>
        <p class="mb-2 text-[15px] text-app-muted">
          {useRecovery ? 'Escribe uno de tus códigos de recuperación. Cada uno sirve una sola vez.' : 'Escribe el código de 6 dígitos que muestra tu app de autenticación.'}
        </p>
        {#if op.phase === 'error'}
          <Alert>{op.message}</Alert>
        {/if}
        <div>
          <label class="label" for="login-code">{useRecovery ? 'Código de recuperación' : 'Código de 6 dígitos'}</label>
          <input id="login-code" bind:this={codeEl} class="field cifra min-h-12 text-lg !tracking-[0.2em]" type="text" inputmode={useRecovery ? 'text' : 'numeric'} autocomplete="one-time-code" autocapitalize="none" spellcheck="false" bind:value={code} />
        </div>
        <button type="submit" class="btn-primary btn-lg" disabled={op.phase === 'loading'}>
          {#if op.phase === 'loading'}<span class="spin"></span>Verificando…{:else}Verificar y entrar{/if}
        </button>
        <div class="flex flex-wrap justify-between gap-2 text-sm">
          <button type="button" class="font-medium text-app-primary hover:underline" onclick={() => { useRecovery = !useRecovery; code = ''; op.reset(); }}>
            {useRecovery ? 'Usar el código de mi app' : 'Usar un código de recuperación'}
          </button>
          <button type="button" class="font-medium text-app-muted hover:text-app-ink" onclick={backToPassword}>← Volver</button>
        </div>
      </form>
    {:else}
    <h1 class="display text-[2.25rem] leading-[1.05] sm:text-[2.5rem]">Entra a tu consultorio</h1>
    <p class="mb-7 mt-2.5 text-[15px] text-app-muted">Consulta tu agenda, tus pacientes y tus cobros.</p>
    <form class="grid gap-5" novalidate onsubmit={submit}>
      {#if op.phase === 'error'}
        <Alert>{op.message}</Alert>
      {/if}

      <div>
        <label class="label" for="login-id">Correo o usuario</label>
        <input id="login-id" bind:this={idEl} class="field min-h-12" type="text" bind:value={identifier} placeholder="tu@correo.com o tu_usuario" autocomplete="username" autocapitalize="none" autocorrect="off" spellcheck="false" aria-invalid={missing.identifier} oninput={() => (missing.identifier = false)} />
      </div>

      <div>
        <div class="flex items-baseline justify-between gap-2">
          <label class="label" for="login-pass">Contraseña</label>
          <a href="/forgot" class="text-sm font-medium text-app-primary hover:underline">¿La olvidaste?</a>
        </div>
        <div class="relative">
          <input id="login-pass" class="field min-h-12 pr-12" type={showPass ? 'text' : 'password'} bind:value={password} placeholder="Tu contraseña" autocomplete="current-password" aria-invalid={missing.password} oninput={() => (missing.password = false)} onkeydown={caps} onkeyup={caps} />
          <button type="button" class="icon-btn absolute right-1 top-1/2 -translate-y-1/2" aria-label={showPass ? 'Ocultar contraseña' : 'Mostrar contraseña'} aria-pressed={showPass} onclick={() => (showPass = !showPass)}>
            <Icon name={showPass ? 'eye-off' : 'eye'} size={20} />
          </button>
        </div>
        {#if capsOn}<p class="mt-1.5 text-[13px] font-medium text-app-warning">Bloq Mayús está activado.</p>{/if}
      </div>

      <button type="submit" class="btn-primary btn-lg" disabled={op.phase === 'loading'}>
        {#if op.phase === 'loading'}<span class="spin"></span>Entrando…{:else}Entrar{/if}
      </button>
    </form>
    {/if}

    {#if !challenge}
      <p class="mt-8 flex flex-wrap items-center justify-between gap-x-4 gap-y-3 border-t border-app-ink/14 pt-6 text-[15px] text-app-muted">
        ¿Aún no tienes cuenta?
        <a href="/register" class="btn-secondary">Crear mi consultorio</a>
      </p>
    {/if}
  </AuthLayout>
{/if}
