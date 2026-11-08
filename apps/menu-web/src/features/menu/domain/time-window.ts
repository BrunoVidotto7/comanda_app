const toMinutes = (time: string) => {
  const [hours, minutes] = time.split(":").map(Number);
  return hours * 60 + minutes;
};

/**
 * Indica se `now` está na janela iniciada no dia informado (0 = domingo).
 * Quando `close` é menor que `open`, a janela atravessa a meia-noite.
 */
export function isWithinWindow(now: Date, day: number, open: string, close: string): boolean {
  const today = now.getDay();
  const yesterday = (today + 6) % 7;
  const current = now.getHours() * 60 + now.getMinutes();
  const start = toMinutes(open);
  const end = toMinutes(close);

  if (start <= end) return day === today && current >= start && current < end;
  return (day === today && current >= start) || (day === yesterday && current < end);
}
