interface Props {
  shiftStart: string;
  shiftEnd: string;
  scheduledBreakMin: number;
  breakUsedMin: number;
  legalBreakMin: number;
  workedMs: number;
}

function timeToMin(t: string) {
  const [h, m] = t.split(":").map(Number);
  return (h || 0) * 60 + (m || 0);
}

export function ShiftProgress({ shiftStart, shiftEnd, scheduledBreakMin, breakUsedMin, legalBreakMin, workedMs }: Props) {
  const startMin = timeToMin(shiftStart);
  let endMin = timeToMin(shiftEnd);
  if (endMin <= startMin) endMin += 24 * 60;
  const totalShiftMin = endMin - startMin;

  const effectiveBreak = Math.max(scheduledBreakMin, legalBreakMin);

  // Progress follows the timer (worked time), not the phone clock.
  const targetMin = Math.max(0, totalShiftMin - effectiveBreak);
  const workedMin = Math.floor(workedMs / 60000);
  const started = workedMs > 0;
  const done = targetMin > 0 && workedMin >= targetMin;
  const shiftPct = targetMin > 0 ? Math.min(100, Math.floor((workedMin / targetMin) * 100)) : 0;
  const remaining = Math.max(0, targetMin - workedMin);
  const remH = Math.floor(remaining / 60), remM = remaining % 60;
  const target = `${Math.floor(targetMin / 60)}h ${targetMin % 60}m`;

  const breakPct = effectiveBreak > 0 ? Math.min(100, Math.round((breakUsedMin / effectiveBreak) * 100)) : 0;
  const breakOver = breakUsedMin > effectiveBreak;

  return (
    <div className="rounded-2xl border border-border bg-card p-4 space-y-4">
      <p className="text-xs font-semibold uppercase tracking-widest text-muted-foreground">Fortschritt</p>

      {/* Shift bar */}
      <div className="space-y-1.5">
        <div className="flex justify-between items-center text-xs">
          <span className="text-muted-foreground">0h</span>
          <span className="font-medium text-foreground">
            {!started ? "Noch nicht gestartet" : done ? "✓ Sollzeit erreicht" : `${shiftPct}% — noch ${remH}h ${remM}m`}
          </span>
          <span className="text-muted-foreground">{target}</span>
        </div>
        <div className="h-2.5 w-full rounded-full bg-secondary overflow-hidden">
          <div
            className="h-full rounded-full bg-primary transition-all duration-500"
            style={{ width: `${shiftPct}%` }}
          />
        </div>
      </div>

      <p className="text-xs text-muted-foreground">Laut Plan: {shiftStart}–{shiftEnd}</p>

      {/* Break bar */}
      <div className="space-y-1.5">
        <div className="flex justify-between items-center text-xs">
          <span className="text-muted-foreground">Pause</span>
          <span className={`font-medium ${breakOver ? "text-destructive" : "text-foreground"}`}>
            {breakUsedMin} / {effectiveBreak} min{breakOver && " (überzogen)"}
          </span>
        </div>
        <div className="h-2.5 w-full rounded-full bg-secondary overflow-hidden">
          <div
            className={`h-full rounded-full transition-all duration-500 ${breakOver ? "bg-destructive" : "bg-amber-500"}`}
            style={{ width: `${breakPct}%` }}
          />
        </div>
      </div>
    </div>
  );
}
