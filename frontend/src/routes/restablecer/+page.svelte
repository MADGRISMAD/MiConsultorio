<script lang="ts">
  import { PASSWORD_MAX, PASSWORD_MIN } from '$lib/limits';
  import Alert from '$lib/components/ui/Alert.svelte';
  import { page } from '$app/state';
  import { api } from '$lib/api';
  import { Op } from '$lib/op.svelte';
  import AuthLayout from '$lib/components/AuthLayout.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';

  const token = $derived(page.url.searchParams.get('token') ?? '');
  let password = $state('');
  let confirm = $state('');
  let show = $state(false);
  let done = $state(false);
  const op = new Op();

  async function submit(e: SubmitEvent) {
    e.preventDefault();
    if (password.length < PASSWORD_MIN) return op.fail(`La contraseña debe tener al menos ${PASSWORD_MIN} caracteres.`);
    if (password !== confirm) return op.fail('Las contraseñas no coinciden.');
    const ok = await op.run(() => api.resetPassword(token, password));
    if (ok) done = true;
  }
</script>

<svelte:head><title>Nueva contraseña · Caresia</title></svelte:head>

<AuthLayout lamina="mano-hueso">
    <h1 class="display text-[2.25rem] leading-[1.05] sm:text-[2.5rem]">{done ? 'Contraseña actualizada' : 'Elige una contraseña nueva'}</h1>

    {#if done}
      <p class="mt-3 text-[15px] leading-relaxed text-app-muted" role="status">Ya puedes entrar con tu contraseña nueva. Cerramos tus sesiones abiertas por seguridad.</p>
      <a href="/login" class="btn-primary btn-lg mt-7">Ir al login</a>
    {:else if !token}
      <Alert class="mt-5">Este enlace está incompleto. Pide uno nuevo.</Alert>
      <a href="/forgot" class="btn-primary btn-lg mt-7">Pedir otro enlace</a>
    {:else}
      <p class="mt-3 text-[15px] text-app-muted">Usa al menos {PASSWORD_MIN} caracteres.</p>
      <form class="mt-7 grid gap-5" novalidate onsubmit={submit}>
        {#if op.phase === 'error'}
          <Alert>{op.message}</Alert>
        {/if}
        <div>
          <label class="label" for="rp-pass">Contraseña nueva</label>
          <div class="relative">
            <input id="rp-pass" class="field min-h-12 pr-12" type={show ? 'text' : 'password'} bind:value={password} maxlength={PASSWORD_MAX} autocomplete="new-password" />
            <button type="button" class="icon-btn absolute right-1 top-1/2 -translate-y-1/2" aria-label={show ? 'Ocultar contraseña' : 'Mostrar contraseña'} aria-pressed={show} onclick={() => (show = !show)}>
              <Icon name={show ? 'eye-off' : 'eye'} size={20} />
            </button>
          </div>
        </div>
        <div>
          <label class="label" for="rp-confirm">Repite la contraseña</label>
          <input id="rp-confirm" class="field min-h-12" type={show ? 'text' : 'password'} bind:value={confirm} maxlength={PASSWORD_MAX} autocomplete="new-password" />
        </div>
        <button type="submit" class="btn-primary btn-lg" disabled={op.phase === 'loading'}>{#if op.phase === 'loading'}<span class="spin"></span>Guardando…{:else}Guardar contraseña{/if}</button>
      </form>
      {#if op.phase === 'error' && /venci|válido/.test(op.message)}
        <a href="/forgot" class="mt-4 block text-center text-sm font-medium text-app-primary hover:underline">Pedir un enlace nuevo</a>
      {/if}
    {/if}
</AuthLayout>
