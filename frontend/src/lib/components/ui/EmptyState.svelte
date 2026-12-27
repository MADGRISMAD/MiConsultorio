<script lang="ts">
  import type { Snippet } from 'svelte';
  import Icon, { type IconName } from './Icon.svelte';

  interface Props {
    icon: IconName;
    title: string;
    text?: string;
    children?: Snippet;
  }
  let { icon, title, text, children }: Props = $props();
</script>

<div class="flex flex-col items-center px-6 py-14 text-center">
  <Icon name={icon} size={30} stroke={1.4} class="text-app-primary" />
  <h3 class="display mt-3 text-xl">{title}</h3>
  {#if text}<p class="mt-1.5 max-w-sm text-sm text-app-muted">{text}</p>{/if}
  {#if children}<div class="mt-5">{@render children()}</div>{/if}
</div>
