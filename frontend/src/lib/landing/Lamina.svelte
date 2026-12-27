<script lang="ts">
  /** Lámina grabada (static/laminas). Decorativa salvo que lleve `alt`. `modo`: cómo se imprime al aparecer. */
  interface Props {
    n: string;
    w: number;
    h: number;
    alt?: string;
    class?: string;
    modo?: 'carga' | 'scroll' | '';
    prioridad?: boolean;
    d?: number;
  }
  let { n, w, h, alt = '', class: cls = '', modo = 'scroll', prioridad = false, d = 0 }: Props = $props();
</script>

<img
  src="/laminas/{n}.webp"
  width={w}
  height={h}
  {alt}
  loading={prioridad ? 'eager' : 'lazy'}
  decoding="async"
  draggable="false"
  style="--d: {d}s"
  class="lamina {n === 'escena' || n === 'pediatria' ? 'con-papel' : ''} select-none {modo === 'carga' ? 'grabar' : modo === 'scroll' ? 'grabar-scroll' : ''} {cls}"
/>
