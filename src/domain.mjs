export function normalizeTrackingUrl(value) {
  const raw = String(value ?? "").trim();
  if (!raw) return null;
  const url = new URL(raw);
  if (url.protocol !== "https:" && url.protocol !== "http:") throw new TypeError("Tracking URL must use http or https.");
  return url.toString();
}
export function csvCell(value) {
  return '"' + String(value ?? "").replace(/"/g, '""') + '"';
}
export function validReportDays(value) {
  const days = Number(value || 30);
  return [7, 30, 90, 365].includes(days) ? days : 30;
}
