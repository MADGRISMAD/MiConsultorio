<script lang="ts">
  // Página pública de una especialidad: mismo diseño que las páginas legales y el blog (menú, pie, tipografías y colores de la portada).
  import { theme } from '$lib/theme.svelte';
  import Footer from './Footer.svelte';
  import Nav from './Nav.svelte';
  import Icon from './Icon.svelte';
  import Lamina from './Lamina.svelte';
  import { plans, registerHref } from './data';
  import { avisoNormas, especialidades, type Especialidad } from './especialidades';

  let { e }: { e: Especialidad } = $props();

  const LAMINAS: Record<string, [string, number, number]> = {
    '/software-dental': ['dental', 860, 758],
    '/software-medico': ['medico', 760, 1212],
    '/software-nutricion': ['nutricion', 860, 948],
    '/software-veterinaria': ['veterinaria', 1100, 599]
  };
  const lamina = $derived(LAMINAS[e.path]);

  const SITE = 'https://caresia.mx';
  const url = $derived(SITE + e.path);
  // Lo que incluye todo plan, tomado de la lista del plan Básico (no se repite aquí lo que es solo de otros planes)
  const incluye = plans[0].features.slice(2, 9);
  // preguntas propias del giro (sin repetir las generales de la portada)
  const otras = $derived(especialidades.filter((x) => x.path !== e.path));

  const ld = $derived(
    JSON.stringify({
      '@context': 'https://schema.org',
      '@graph': [
        {
          '@type': 'SoftwareApplication',
          '@id': `${url}#app`,
          name: `Caresia para ${e.tab.toLowerCase()}`,
          applicationCategory: 'HealthApplication',
          operatingSystem: 'Web',
          inLanguage: 'es-MX',
          url,
          description: e.description,
          publisher: { '@id': `${SITE}/#org` },
          offers: plans.map((p) => {
            const price = p.price.replace(/[^0-9.]/g, '');
            return { '@type': 'Offer', name: p.name, price, priceCurrency: 'MXN', availability: 'https://schema.org/InStock', url: `${SITE}/#precios`, priceSpecification: { '@type': 'UnitPriceSpecification', price, priceCurrency: 'MXN', unitText: 'MONTH', valueAddedTaxIncluded: false } };
          })
        },
        { '@type': 'FAQPage', '@id': `${url}#faq`, mainEntity: e.faqs.map((f) => ({ '@type': 'Question', name: f.q, acceptedAnswer: { '@type': 'Answer', text: f.a } })) },
        {
          '@type': 'BreadcrumbList',
          itemListElement: [
            { '@type': 'ListItem', position: 1, name: 'Inicio', item: `${SITE}/` },
            { '@type': 'ListItem', position: 2, name: 'Especialidades', item: `${SITE}/#especialidades` },
            { '@type': 'ListItem', position: 3, name: e.tab, item: url }
          ]
        }
      ]
    }).replace(/</g, '\\u003c')
  );

  $effect(() => theme.init());
</script>

<svelte:head>
  <title>{e.title}</title>
  <meta name="description" content={e.description} />
  <link rel="canonical" href={url} />
  <meta property="og:type" content="website" />
  <meta property="og:site_name" content="Caresia" />
  <meta property="og:locale" content="es_MX" />
  <meta property="og:url" content={url} />
  <meta property="og:title" content={e.title} />
  <meta property="og:description" content={e.description} />
  <meta property="og:image" content="{SITE}/og.png" />
  <meta name="twitter:card" content="summary_large_image" />
  <!-- eslint-disable-next-line svelte/no-at-html-tags -->
  {@html `<script type="application/ld+json">${ld}<` + `/script>`}
</svelte:head>

<div class="landing grabado min-h-screen overflow-x-clip bg-paper font-body text-ink antialiased selection:bg-signal selection:text-white" data-theme={theme.mode}>
  <Nav home="/" />

  <main class="mx-auto max-w-[1360px] px-5 pb-28 pt-32 sm:px-8 sm:pt-40">
    <div class="grid gap-10 lg:grid-cols-[1.15fr_1fr] lg:items-center lg:gap-16">
      <div>
        <h1 class="font-display text-[clamp(2.5rem,5.2vw,4.5rem)] leading-[1.04] tracking-[-0.03em] [text-wrap:balance]">{e.h1}</h1>
        <p class="mt-6 max-w-2xl text-lg leading-relaxed text-ink-soft [text-wrap:pretty] sm:text-xl">{e.lead}</p>
        <div class="mt-8 flex flex-wrap items-center gap-x-6 gap-y-3">
          <a href={registerHref} class="inline-flex h-14 items-center rounded-lg bg-ink px-7 text-[17px] font-medium text-paper transition-colors hover:bg-signal">Probar gratis</a>
          <a href="/#precios" class="py-2 text-[17px] font-medium underline decoration-ink/30 underline-offset-[6px] transition-colors hover:decoration-ink">Ver precios</a>
        </div>
      </div>
      {#if lamina}<Lamina n={lamina[0]} w={lamina[1]} h={lamina[2]} modo="carga" prioridad class="mx-auto max-h-[22rem] w-full object-contain lg:max-h-[36rem]" />{/if}
    </div>

    <section aria-labelledby="hecho" class="mt-20 border-t border-ink/10 pt-12">
      <h2 id="hecho" class="font-display text-[clamp(2rem,5vw,3.25rem)] leading-tight tracking-[-0.02em]">Hecho para tu práctica</h2>
      <p class="mt-5 max-w-2xl text-lg leading-relaxed text-ink-soft [text-wrap:pretty]">{e.text} Elige tu giro y Caresia ajusta formularios, secciones y reportes; si atiendes más de uno, conviven en el mismo consultorio.</p>
      <ul class="mt-8 grid gap-4 md:grid-cols-2">
        {#each e.chips as c}
          <li class="flex gap-4 rounded-xl bg-panel p-6 ring-1 ring-ink/10"><Icon name="check" class="mt-1 h-5 w-5 flex-none text-signal" strokeWidth={2.4} /><span class="text-[17px] font-medium leading-snug">{c}</span></li>
        {/each}
      </ul>
      <div class="mt-4 grid gap-4 md:grid-cols-2">
        {#each e.extras as x}
          <div class="rounded-xl bg-panel p-6 ring-1 ring-ink/10"><h3 class="font-display text-[1.6rem] leading-tight">{x.titulo}</h3><p class="mt-3 text-[16px] leading-relaxed text-ink-soft [text-wrap:pretty]">{x.texto}</p></div>
        {/each}
      </div>
      <p class="mt-6 max-w-3xl rounded-2xl bg-ink/[0.04] px-5 py-4 text-[14px] leading-relaxed text-ink-soft ring-1 ring-ink/10" role="note">{avisoNormas}</p>
    </section>

    <section aria-labelledby="incluye" class="mt-20 border-t border-ink/10 pt-12">
      <h2 id="incluye" class="font-display text-[clamp(2rem,5vw,3.25rem)] leading-tight tracking-[-0.02em]">Lo que ya incluye desde el plan Básico</h2>
      <ul class="mt-8 grid gap-x-10 gap-y-3 md:grid-cols-2">
        {#each incluye as f}<li class="flex gap-3 text-[16px] leading-snug text-ink-soft"><Icon name="check" class="mt-0.5 h-4 w-4 flex-none text-mint" strokeWidth={2.4} />{f}</li>{/each}
      </ul>
    </section>

    <section aria-labelledby="precios" class="mt-20 border-t border-ink/10 pt-12">
      <h2 id="precios" class="font-display text-[clamp(2rem,5vw,3.25rem)] leading-tight tracking-[-0.02em]">Precios en pesos, sin sorpresas</h2>
      <p class="mt-5 max-w-2xl text-lg leading-relaxed text-ink-soft">Tres planes mensuales, más IVA. Empiezas en el Básico y cambias de plan cuando lo necesites.</p>
      <ul class="mt-8 grid gap-4 md:grid-cols-3">
        {#each plans as p}
          <li class="rounded-xl bg-panel p-6 ring-1 ring-ink/10">
            <p class="text-[16px] font-semibold text-ink">{p.name}</p>
            <p class="mt-3 font-display text-5xl leading-none">{p.price}<span class="ml-2 font-body text-[14px] text-ink-soft">{p.period}</span></p>
            <p class="mt-3 text-[15px] text-ink-soft">{p.tagline}</p>
          </li>
        {/each}
      </ul>
      <p class="mt-6 text-[15px] text-ink-soft">Detalle completo de cada plan en <a href="/#precios" class="text-ink underline decoration-ink/30 underline-offset-4 hover:decoration-ink">la sección de precios</a>.</p>
    </section>

    <section aria-labelledby="preguntas" class="mt-20 border-t border-ink/10 pt-12">
      <h2 id="preguntas" class="font-display text-[clamp(2rem,5vw,3.25rem)] leading-tight tracking-[-0.02em]">Preguntas frecuentes</h2>
      <dl class="mt-8 max-w-3xl divide-y divide-ink/10">
        {#each e.faqs as f}
          <div class="py-6"><dt class="text-[18px] font-medium text-ink">{f.q}</dt><dd class="mt-2 text-[16px] leading-relaxed text-ink-soft [text-wrap:pretty]">{f.a}</dd></div>
        {/each}
      </dl>
    </section>

    <section aria-labelledby="leer" class="mt-20 border-t border-ink/10 pt-12">
      <h2 id="leer" class="font-display text-[clamp(2rem,5vw,3.25rem)] leading-tight tracking-[-0.02em]">Para seguir leyendo</h2>
      <ul class="mt-8 grid gap-3 text-[17px]">
        {#each e.articles as a}<li><a href="/blog/{a.slug}" class="text-ink underline decoration-ink/30 underline-offset-4 hover:decoration-ink">{a.title}</a></li>{/each}
        <li><a href="/blog" class="text-ink-soft underline decoration-ink/20 underline-offset-4 hover:text-ink">Todos los artículos del blog</a></li>
      </ul>
      <p class="mt-10 text-[16px] font-semibold text-ink">Otras especialidades</p>
      <ul class="mt-3 flex flex-wrap gap-2">
        {#each otras as o}<li><a href={o.path} class="inline-flex h-10 items-center rounded-lg px-4 text-[14px] text-ink ring-1 ring-inset ring-ink/20 transition-colors hover:bg-ink/5">{o.tab}</a></li>{/each}
      </ul>
    </section>
  </main>

  <Footer home="/" />
</div>
