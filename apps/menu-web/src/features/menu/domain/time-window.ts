const toMinutes = (time: string) => {
  const [hours, minutes] = time.split(":").map(Number);
  return hours * 60 + minutes;
};

/**
 * Tells whether `now` is in the window that starts on the given day (0 = Sunday).
 * When `close` is earlier than `open`, the window crosses midnight.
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
