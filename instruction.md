Build a clean and polished FilterPanel for the trail list page that feels simple and easy to use.

On desktop, show it as a sticky left sidebar, about 288px wide, inside a white rounded card with padding, a soft border, and a light shadow.

On mobile, do not show the full panel right away. Instead, show a Filters button near the top-right. When the user taps it, open a right-side drawer with a dark overlay behind it. The drawer should close when the user taps the overlay or the X button.

Inside the panel, add these controls in this order: a Search input with a magnifying-glass icon and the placeholder “Trail name or location…”, a Difficulty section with pill buttons for easy, moderate, hard, and expert, a Length (Max Km) slider from 1 to 50 with the current value shown on the right like “50km”, and a full-width Reset Filters button at the bottom.

Every filter should update the results right away, so do not add an Apply button. Any time the user types, clicks, or changes a filter, apply it immediately and reset pagination by setting the offset to 0.

Typing in Search should filter by text. Clicking a Difficulty button should turn it on or off. Moving the Length slider should update the maximum trail length. Clicking Reset Filters should clear all selected filters while keeping the current list limit, or use 20 if no limit has been set.

Keep the whole panel responsive, clean, and easy to use on both desktop and mobile.