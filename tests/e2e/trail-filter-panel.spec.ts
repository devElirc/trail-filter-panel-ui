import { expect, test } from "@playwright/test";

test("desktop shows a sticky filter sidebar with the required controls", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");

  const panel = page.locator('aside, .filter-panel, [class*="filter-panel"]').first();
  await expect(panel).toBeVisible();
  await expect(panel).toHaveCSS("position", "sticky");
  await expect(panel).toHaveCSS("width", "288px");
  await expect(page.getByPlaceholder("Trail name or location...")).toBeVisible();
  await expect(page.getByRole("button", { name: "easy" })).toBeVisible();
  await expect(page.getByRole("slider", { name: /Length \(Max Km\)/i })).toBeVisible();
  await expect(page.getByRole("button", { name: "Reset Filters" })).toBeVisible();
});

test("search applies immediately and resets pagination offset to 0", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");

  await page.getByRole("button", { name: "Next" }).click();
  await expect(page.getByText(/Offset 20\b/i)).toBeVisible();

  await page.getByPlaceholder("Trail name or location...").fill("cascade");

  await expect(page.getByText(/Offset 0\b/i)).toBeVisible();
  await expect(page.getByText(/2 trail results/i)).toBeVisible();
  await expect(page.getByRole("heading", { name: "Cascade Pass Ridge" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "North Cascade Traverse" })).toBeVisible();
});

test("difficulty pills toggle on and off while filtering immediately", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");

  const hard = page.getByRole("button", { name: "hard" });
  await hard.click();

  await expect(hard).toHaveAttribute("aria-pressed", "true");
  await expect(page.getByText(/6 trail results/i)).toBeVisible();
  await expect(page.getByRole("heading", { name: "Granite Spine" })).toBeVisible();

  await hard.click();
  await expect(hard).toHaveAttribute("aria-pressed", "false");
  await expect(page.getByText(/24 trail results/i)).toBeVisible();
});

test("length slider updates the label and filters down the results", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");

  const slider = page.getByRole("slider", { name: /Length \(Max Km\)/i });
  await slider.fill("12");

  await expect(page.getByText(/^12km$/)).toBeVisible();
  await expect(page.getByText(/5 trail results/i)).toBeVisible();
  await expect(page.getByRole("heading", { name: "Fern Hollow Loop" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Granite Spine" })).toBeHidden();
});

test("reset clears filters, restores offset, and keeps the selected limit", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");

  await page.getByLabel("Items per page").selectOption("8");
  await page.getByRole("button", { name: "Next" }).click();
  await page.getByPlaceholder("Trail name or location...").fill("lake");
  await page.getByRole("button", { name: "moderate" }).click();
  await page.getByRole("slider", { name: /Length \(Max Km\)/i }).fill("18");
  await page.getByRole("button", { name: "Reset Filters" }).click();

  await expect(page.getByPlaceholder("Trail name or location...")).toHaveValue("");
  await expect(page.getByRole("button", { name: "moderate" })).toHaveAttribute("aria-pressed", "false");
  await expect(page.getByText(/^50km$/)).toBeVisible();
  await expect(page.getByText(/Offset 0\b/i)).toBeVisible();
  await expect(page.getByText(/Limit 8\b/i)).toBeVisible();
});

test("mobile opens and closes the filter drawer from the button, overlay, and close button", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");

  const filtersButton = page.getByRole("button", { name: "Filters" });
  const drawer = page.locator('aside, .filter-panel, [class*="filter-panel"]').first();
  const overlay = page.locator('.mobile-overlay, [class*="overlay"]').first();
  const closeButton = page.getByRole("button", { name: "Close filters" });

  await expect(filtersButton).toBeVisible();
  await filtersButton.click();
  await expect(closeButton).toBeVisible();
  await expect(drawer).toBeVisible();
  await expect(overlay).toBeVisible();

  await overlay.click({ position: { x: 10, y: 10 } });
  await expect(closeButton).not.toBeVisible();

  await filtersButton.click();
  await closeButton.click();
  await expect(closeButton).not.toBeVisible();
});
