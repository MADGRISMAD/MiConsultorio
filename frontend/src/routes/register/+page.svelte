<script lang="ts">
  import { PASSWORD_MAX, PASSWORD_MIN } from '$lib/limits';
  import Alert from '$lib/components/ui/Alert.svelte';
  import { goto } from '$app/navigation';
  import { api } from '$lib/api';
  import { tick } from 'svelte';
  import { page } from '$app/state';
  import { PLAN_NAMES } from '$lib/types';
  import { session } from '$lib/session.svelte';
  import { Op } from '$lib/op.svelte';
  import AuthLayout from '$lib/components/AuthLayout.svelte';
  import Spinner from '$lib/components/Spinner.svelte';
  import Icon from '$lib/components/ui/Icon.svelte';

  let clinicName = $state('');
  let phone = $state('');
  let email = $state('');
  let personName = $state('');
  let username = $state('');
  let password = $state('');
  let confirm = $state('');
  let showPass = $state(false);
  let accepted = $state(false);
  let touched = $state(false);
  const op = new Op();
  // the e-mail is verified before the account is created: a code of 6 digits arrives in the mailbox
  let codeStep = $state(false);
  let emailCode = $state('');
  let resendIn = $state(0);
  let resendTimer: ReturnType<typeof setInterval> | undefined;
  const code = $derived(emailCode.replace(/\D/g, ''));
  $effect(() => () => clearInterval(resendTimer));

  function startResendWait() {
    clearInterval(resendTimer);
    resendIn = 60;
    resendTimer = setInterval(() => {
      resendIn -= 1;
      if (resendIn <= 0) clearInterval(resendTimer);
    }, 1000);
  }
  async function askForCode() {
    codeStep = true;
    emailCode = '';
    startResendWait();
    await tick();
    document.getElementById('r-code')?.focus();
  }
  async function resend() {
    let required = true;
    if (await op.run(async () => (required = (await api.sendRegisterCode(email.trim())).required))) {
      if (required) await askForCode();
    }
  }
  // the card pressed on the site ("Probar gratis"): the account starts on Básico and the team activates the plan asked for
  const requestedPlan = $derived(page.url.searchParams.get('plan') ?? '');
  const requestedName = $derived(Object.hasOwn(PLAN_NAMES, requestedPlan) ? PLAN_NAMES[requestedPlan] : '');

  $effect(() => {
    if (session.status === 'authenticated') goto(session.home, { replaceState: true });
  });

  // 0..3 — length, mixed case/digits, symbols or long
  const strength = $derived.by(() => {
    let s = 0;
    if (password.length >= PASSWORD_MIN) s++;
    if (/[a-z]/.test(password) && /[A-Z]/.test(password) && /\d/.test(password)) s++;
    if (password.length >= 12 || /[^A-Za-z0-9]/.test(password)) s++;
    return password ? Math.max(1, s) : 0;
  });
  const strengthLabel = ['', 'Débil', 'Aceptable', 'Fuerte'];

  const problems = $derived({
    clinicName: clinicName.trim().length < 2 ? 'Escribe el nombre de tu consultorio.' : '',
    email: !/^\S+@\S+\.\S+$/.test(email.trim()) ? 'Escribe un correo válido.' : '',
    personName: personName.trim().length < 2 ? 'Escribe tu nombre.' : '',
    username: !/^[A-Za-z0-9._-]{3,64}$/.test(username.trim()) ? 'Mínimo 3 caracteres: letras, números, punto, guion o guion bajo.' : '',
    password: password.length < PASSWORD_MIN ? `Mínimo ${PASSWORD_MIN} caracteres.` : '',
    confirm: confirm !== password ? 'Las contraseñas no coinciden.' : '',
    accepted: !accepted ? 'Debes aceptar los términos.' : ''
  });
  const valid = $derived(Object.values(problems).every((p) => !p));

  async function submit(e: SubmitEvent) {
    e.preventDefault();
    touched = true;
    if (!valid) {
      op.fail('Revisa los campos marcados.');
      return;
    }
    if (!codeStep) {
      // step 1: the code is mailed (a server that cannot send mail does not ask for it)
      let required = false;
      if (!(await op.run(async () => (required = (await api.sendRegisterCode(email.trim())).required)))) return;
      if (required) {
        await askForCode();
        return;
      }
    } else if (code.length !== 6) {
      op.fail('Escribe el código de 6 dígitos que te enviamos al correo.');
      document.getElementById('r-code')?.focus();
      return;
    }
    await op.run(() =>
      session.register({
        clinic_name: clinicName.trim(), phone: phone.trim(), name: personName.trim(), email: email.trim(), username: username.trim(), password,
        accepted_terms: accepted, requested_plan: requestedName ? requestedPlan : '', email_code: codeStep ? code : undefined
      })
    );
  }
</script>

<svelte:head><title>Crear mi consultorio · Caresia</title></svelte:head>

{#snippet err(key: keyof typeof problems)}
  {#if touched && problems[key]}<p class="mt-1 text-[13px] font-medium text-app-danger">{problems[key]}</p>{/if}
{/snippet}

{#if session.status === 'loading'}
  <Spinner />
{:else}
  <AuthLayout wide lamina="medico">
    <header class="mb-7">
      <h1 class="display text-[2.25rem] leading-[1.05] sm:text-[2.5rem]">{codeStep ? 'Confirma tu correo' : 'Crea tu consultorio'}</h1>
      <p class="mt-2.5 text-[15px] text-app-muted">
        {#if codeStep}
          Te enviamos un código de 6 dígitos a <strong class="font-semibold text-app-ink">{email.trim()}</strong>. Revisa también la carpeta de spam.
        {:else}
          Catorce días de prueba. Después de crear la cuenta te ayudamos a configurar lo demás.
        {/if}
      </p>
    </header>

    {#if requestedName}
      <p class="mb-6 flex items-start gap-2.5 rounded-xl bg-app-primary/10 px-3.5 py-3 text-sm" role="status">
        <Icon name="check" size={18} class="mt-0.5 flex-none text-app-primary" />
        <span>Tu solicitud de demo del plan <strong>{requestedName}</strong> se enviará al crear tu cuenta. Crea tu cuenta para continuar: empiezas con 14 días de prueba y te activamos el plan que pediste.</span>
      </p>
    {/if}

    <form class="grid gap-7" novalidate onsubmit={submit}>
      {#if op.phase === 'error'}
        <Alert>{op.message}</Alert>
      {/if}

      <!-- con el código enviado, los datos quedan plegados: ese paso solo pide el código -->
      <fieldset class="{codeStep ? 'hidden' : 'grid'} gap-x-4 gap-y-4 sm:grid-cols-2">
        <legend class="mb-3 font-semibold">Tu consultorio</legend>
        <div>
          <label class="label" for="r-name">Nombre del consultorio</label>
          <input id="r-name" class="field" bind:value={clinicName} placeholder="Ej. Clínica Sol" autocomplete="organization" aria-invalid={touched && !!problems.clinicName} />
          {@render err('clinicName')}
        </div>
        <div>
          <label class="label" for="r-phone">Celular <span class="font-normal text-app-muted">(opcional)</span></label>
          <input id="r-phone" class="field" type="tel" bind:value={phone} placeholder="55 1234 5678" autocomplete="tel" />
        </div>
      </fieldset>

      <fieldset class="{codeStep ? 'hidden' : 'grid'} gap-x-4 gap-y-4 border-t border-app-ink/14 pt-6 sm:grid-cols-2">
        <legend class="float-left -mb-1 w-full font-semibold sm:col-span-2">Tu cuenta de administrador</legend>
        <div class="sm:col-span-2">
          <label class="label" for="r-person">Tu nombre</label>
          <input id="r-person" class="field" bind:value={personName} placeholder="Nombre y apellido" autocomplete="name" aria-invalid={touched && !!problems.personName} />
          {@render err('personName')}
        </div>
        <div>
          <label class="label" for="r-email">Correo electrónico</label>
          <input id="r-email" class="field" type="email" bind:value={email} oninput={() => (codeStep = false)} placeholder="consultorio@correo.com" autocomplete="email" autocapitalize="none" aria-invalid={touched && !!problems.email} />
          {@render err('email')}
        </div>
        <div>
          <label class="label" for="r-user">Usuario</label>
          <input id="r-user" class="field" bind:value={username} placeholder="admin" autocomplete="username" autocapitalize="none" aria-invalid={touched && !!problems.username} />
          {@render err('username')}
        </div>
        <div>
          <label class="label" for="r-pass">Contraseña</label>
          <div class="relative">
            <input id="r-pass" class="field pr-12" type={showPass ? 'text' : 'password'} bind:value={password} placeholder="Mínimo {PASSWORD_MIN} caracteres" autocomplete="new-password" maxlength={PASSWORD_MAX} aria-invalid={touched && !!problems.password} />
            <button type="button" class="icon-btn absolute right-1 top-1/2 -translate-y-1/2" aria-label={showPass ? 'Ocultar contraseña' : 'Mostrar contraseña'} aria-pressed={showPass} onclick={() => (showPass = !showPass)}>
              <Icon name={showPass ? 'eye-off' : 'eye'} size={20} />
            </button>
          </div>
          {#if password}
            <div class="mt-2 grid grid-cols-[repeat(3,1fr)_auto] items-center gap-1.5" aria-label="Seguridad de la contraseña: {strengthLabel[strength]}">
              {#each [1, 2, 3] as bar}
                <i class="h-1 rounded-full {strength >= bar ? (strength === 1 ? 'bg-app-danger' : strength === 2 ? 'bg-app-warning' : 'bg-app-success') : 'bg-app-ink/12'}"></i>
              {/each}
              <span class="ml-1 text-xs font-medium text-app-muted">{strengthLabel[strength]}</span>
            </div>
          {/if}
          {@render err('password')}
        </div>
        <div>
          <label class="label" for="r-confirm">Confirmar contraseña</label>
          <input id="r-confirm" class="field" type={showPass ? 'text' : 'password'} bind:value={confirm} autocomplete="new-password" maxlength={PASSWORD_MAX} aria-invalid={touched && !!problems.confirm} />
          {@render err('confirm')}
        </div>
      </fieldset>

      <div hidden={codeStep}>
        <label class="flex min-h-11 cursor-pointer items-center gap-3 text-[15px] text-app-muted">
          <input type="checkbox" class="check" bind:checked={accepted} />
          <span>Acepto los <a href="/terminos" target="_blank" rel="noopener" class="font-semibold text-app-primary hover:underline">términos</a> y el <a href="/privacidad" target="_blank" rel="noopener" class="font-semibold text-app-primary hover:underline">aviso de privacidad</a>.</span>
        </label>
        {@render err('accepted')}
      </div>

      {#if codeStep}
        <div>
          <label class="label" for="r-code">Código de verificación</label>
          <input id="r-code" class="field cifra min-h-14 text-center text-2xl !tracking-[0.4em] placeholder:font-normal placeholder:text-app-muted/60" bind:value={emailCode} inputmode="numeric" autocomplete="one-time-code" maxlength="7" placeholder="000000" />
          <p class="mt-3 flex flex-wrap justify-between gap-2 text-sm">
            <button type="button" class="font-medium text-app-muted hover:text-app-ink" onclick={() => (codeStep = false)}>Corregir mis datos</button>
            <button type="button" class="font-semibold text-app-primary hover:underline disabled:text-app-muted disabled:no-underline" disabled={resendIn > 0 || op.phase === 'loading'} onclick={resend}>
              {resendIn > 0 ? `Reenviar en ${resendIn} s` : 'Reenviar código'}
            </button>
          </p>
        </div>
      {/if}

      <button type="submit" class="btn-primary btn-lg" disabled={op.phase === 'loading'}>
        {#if op.phase === 'loading'}<span class="spin"></span>{codeStep ? 'Verificando…' : 'Enviando código…'}{:else if codeStep}Verificar y crear mi consultorio{:else}Crear mi consultorio{/if}
      </button>
    </form>

    <p class="mt-6 text-[15px] text-app-muted">¿Ya tienes cuenta? <a href="/login" class="font-semibold text-app-primary hover:underline">Inicia sesión</a></p>
  </AuthLayout>
{/if}
