<script lang="ts">
  import Permisos from './screens/Permisos.svelte';

  // Solo lo verificable en el código: permisos por rol y por persona, 2FA, registro de quién abre cada expediente (record_access),
  // cifrado AES-256-GCM por campo (fieldcrypt), exportación y respaldo diario. No prometer de más.
  const points = [
    { title: 'Define quién ve qué', text: 'Cada rol accede solo a lo que le toca, y puedes activar la verificación en dos pasos.' },
    { title: 'Sabes quién abrió cada expediente', text: 'Queda registro de cada persona que abre un expediente y cuándo lo hizo.' },
    { title: 'Los datos sensibles se guardan cifrados', text: 'Notas de consulta, diagnósticos, antecedentes y alergias se almacenan cifrados con AES-256.' }
  ];
</script>

<section id="seguridad" class="scroll-mt-20 bg-desk">
  <div class="mx-auto grid max-w-[1360px] gap-12 px-5 py-16 sm:px-8 lg:grid-cols-[1fr_1.1fr] lg:items-center lg:gap-20 lg:py-28">
    <div>
      <h2 class="font-display text-[clamp(2.25rem,4.4vw,4rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">Información clínica, con acceso controlado.</h2>
      <p class="mt-5 max-w-lg text-lg leading-relaxed text-ink-soft [text-wrap:pretty]">Un expediente es de lo más privado que existe. Por eso no basta con una contraseña.</p>
      <div aria-hidden="true" class="mt-10 rounded-xl bg-panel p-5 shadow-[0_30px_60px_-34px_rgb(var(--l-shade)/0.4)] sm:p-8"><Permisos /></div>
    </div>
    <div>
      <dl class="divide-y divide-ink/15 border-y border-ink/15">
        {#each points as p}
          <div class="py-7">
            <dt class="font-display text-[1.75rem] leading-tight tracking-[-0.01em]">{p.title}</dt>
            <dd class="mt-2 max-w-lg text-[17px] leading-relaxed text-ink-soft">{p.text}</dd>
          </div>
        {/each}
      </dl>
      <p class="mt-6 max-w-lg text-[17px] leading-relaxed text-ink-soft">Además: respaldo diario automático y descarga de toda tu información cuando la necesites.</p>
    </div>
  </div>
</section>
