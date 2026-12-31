import test from "node:test";
import assert from "node:assert/strict";
import { normalizeTrackingUrl, csvCell, validReportDays } from "../src/domain.mjs";
test("tracking URLs accept HTTP(S) and normalize", () => {
  assert.equal(normalizeTrackingUrl("https://carrier.example/track?id=42"), "https://carrier.example/track?id=42");
  assert.equal(normalizeTrackingUrl(""), null);
});
test("tracking URLs reject unsafe protocols and malformed URLs", () => {
  assert.throws(() => normalizeTrackingUrl("javascript:alert(1)"), /http or https/);
  assert.throws(() => normalizeTrackingUrl("not a URL"));
});
test("CSV cells escape quotes and preserve delimiter safety", () => {
  assert.equal(csvCell('A,"B"'), '"A,""B"""');
  assert.equal(csvCell(null), '""');
});
test("report windows are allow-listed", () => {
  assert.equal(validReportDays("90"), 90);
  assert.equal(validReportDays("999"), 30);
  assert.equal(validReportDays(undefined), 30);
});
