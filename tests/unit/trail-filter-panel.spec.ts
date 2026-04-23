import { describe, expect, it } from "vitest";
import fs from "node:fs";

const appHtmlPath = `${process.env.APP_DIR || "/app"}/index.html`;
const quote = String.raw`["']`;

function readHtml() {
  if (!fs.existsSync(appHtmlPath)) {
    throw new Error(`Missing ${appHtmlPath}`);
  }

  return fs.readFileSync(appHtmlPath, "utf8");
}

describe("trail filter panel markup contract", () => {
  it("includes the search, difficulty, slider, and reset controls", () => {
    const html = readHtml();

    expect(html).toMatch(new RegExp(`placeholder=${quote}Trail name or location\\.\\.\\.${quote}`));
    expect(html).toContain("easy");
    expect(html).toContain("moderate");
    expect(html).toContain("hard");
    expect(html).toContain("expert");
    expect(html).toMatch(new RegExp(`type=${quote}range${quote}`));
    expect(html).toMatch(new RegExp(`min=${quote}1${quote}`));
    expect(html).toMatch(new RegExp(`max=${quote}50${quote}`));
    expect(html).toContain("Reset Filters");
  });

  it("includes the required built-in trail data across all difficulty levels", () => {
    const html = readHtml();

    expect(html).toContain("Fern Hollow Loop");
    expect(html).toContain("Cascade Pass Ridge");
    expect(html).toContain("North Cascade Traverse");
    expect(html).toContain("Raven Horn Circuit");
    expect(html).toContain("Portland");
    expect(html).toContain("Durango");
    expect(html).toContain("easy");
    expect(html).toContain("moderate");
    expect(html).toContain("hard");
    expect(html).toContain("expert");
  });

  it("includes sticky desktop sidebar styling", () => {
    const html = readHtml();

    expect(html).toMatch(/position\s*:\s*sticky/i);
    expect(html).toMatch(/(--sidebar-w\s*:\s*288px|width\s*:\s*288px|width\s*:\s*var\(--sidebar-w\))/i);
    expect(html).toMatch(/box-shadow\s*:/i);
    expect(html).toMatch(/border-radius\s*:/i);
  });

  it("includes mobile drawer and overlay hooks", () => {
    const html = readHtml();

    expect(html).toContain("Filters");
    expect(html).toMatch(/overlay/i);
    expect(html).toMatch(/drawer/i);
    expect(html).toMatch(/(Close filters|close-drawer-btn|closeDrawerBtn|&times;|×)/i);
    expect(html).toMatch(/@media\s*\(max-width:\s*(768|800)px\)/i);
  });

  it("includes a results toolbar with count, offset, limit, and pager controls", () => {
    const html = readHtml();

    expect(html).toMatch(/(trail results|result-count|results-toolbar)/i);
    expect(html).toMatch(/offset/i);
    expect(html).toMatch(/limit/i);
    expect(html).toMatch(/(Previous|Prev)/i);
    expect(html).toMatch(/Next/i);
  });
});
