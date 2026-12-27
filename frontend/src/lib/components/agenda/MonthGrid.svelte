<script lang="ts">
  import { STATUS_META, isActive, type Appt, type Professional, type TimeBlock } from '$lib/types/agenda';
  import type { MonthLoadDay } from '$lib/types/waitlist';
  import { WEEKDAY_SHORT, fullName, monthDays, parseDay, proColor, todayStr } from './util';

  interface Props {
    cursor: string;
    appts: Appt[];
    blocks: TimeBlock[];
    pros: Professional[];
    onday: (day: string) => void;
    onopen: (a: Appt) => void;
    /** how full each day is (from /agenda/month-load); optional */
    load?: Map<string, MonthLoadDay>;
  }
  let { cursor, appts, blocks, pros, onday, onopen, load }: Props = $props();
  const loadColor = (l: number) => (l >= 0.9 ? 'bg-app-danger' : l >= 0.6 ? 'bg-app-warning' : 'bg-app-success');

  const today = todayStr();
  const days = $derived(monthDays(cursor));
  const month = $derived(cursor.slice(0, 7));
  const byDay = $derived.by(() => {
    const m = new Map<string, Appt[]>();
    for (const a of appts) {
      if (!isActive(a)) continue;
      const l = m.get(a.date) ?? [];
      l.push(a);
      m.set(a.date, l);
    }
    return m;
  });
  const blocked = (d: string) => blocks.some((b) => b.date_from <= d && d <= b.date_to && !b.startHour);
  const MAX = 3;
</script>

<div class="overflow-x-auto">
  <div class="min-w-[34rem]">
    <div class="grid grid-cols-7 border-b border-app-ink/10">
      {#each WEEKDAY_SHORT as w}
        <div class="px-2 py-2 text-center text-[13px] font-medium text-app-muted">{w}</div>
      {/each}
    </div>
    <div class="grid grid-cols-7">
      {#each days as d (d)}
        {@const list = byDay.get(d) ?? []}
        <div class="min-h-[6.5rem] border-b border-l border-app-ink/10 p-1 first:border-l-0 [&:nth-child(7n+1)]:border-l-0 {d.slice(0, 7) === month ? '' : 'bg-app-ink/[0.03]'} {blocked(d) ? 'month-block' : ''}">
          <button type="button" class="mb-1 grid h-7 min-w-7 place-items-center rounded-md px-1 text-[13px] font-medium hover:bg-app-ink/8 {d === today ? 'bg-app-ink text-app-panel hover:bg-app-ink' : d.slice(0, 7) === month ? '' : 'text-app-muted'}" onclick={() => onday(d)} aria-label="Ver el día {parseDay(d).toLocaleDateString('es-MX', { day: 'numeric', month: 'long' })}">{parseDay(d).getDate()}</button>
          {#if load?.get(d) && !load.get(d)?.blocked && (load.get(d)?.capacity_minutes ?? 0) > 0}
            {@const l = load.get(d)!}
            <div class="mb-1 h-1 overflow-hidden rounded-full bg-app-ink/10" title="{Math.round(l.load * 100)}% de ocupación" aria-hidden="true"><div class="h-full {loadColor(l.load)}" style="width:{Math.min(100, Math.round(l.load * 100))}%"></div></div>
          {/if}
          {#each list.slice(0, MAX) as a (a.id)}
            <button type="button" class="mb-0.5 flex min-h-6 w-full items-center gap-1 rounded border px-1 text-left text-xs {STATUS_META[a.status].card}" onclick={() => onopen(a)}>
              <span class="h-1.5 w-1.5 flex-none rounded-full" style="background:{proColor(pros, a.professional_id)}" aria-hidden="true"></span><span class="truncate"><span class="tabular-nums">{a.startHour}</span> {fullName(a)}</span>
            </button>
          {/each}
          {#if list.length > MAX}
            <button type="button" class="px-1 text-xs font-medium text-app-primary hover:underline" onclick={() => onday(d)}>+{list.length - MAX} más</button>
          {/if}
        </div>
      {/each}
    </div>
  </div>
</div>

<style>
  .month-block {
    background-image: repeating-linear-gradient(135deg, rgb(var(--app-ink) / 0.1) 0 6px, rgb(var(--app-ink) / 0.02) 6px 12px);
  }
</style>
