#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-/app}"
mkdir -p "$APP_DIR"

cat > "$APP_DIR/index.html" <<'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Trail Filter Panel</title>
    <style>
      :root {
        --bg: #eef3ee;
        --card: #ffffff;
        --ink: #163124;
        --muted: #66756d;
        --line: #dce5de;
        --accent: #2d6b4f;
        --accent-soft: #e2f1e8;
        --shadow: 0 18px 40px rgba(23, 52, 37, 0.08);
      }

      * {
        box-sizing: border-box;
      }

      body {
        margin: 0;
        font-family: "Trebuchet MS", "Segoe UI", sans-serif;
        color: var(--ink);
        background:
          radial-gradient(circle at top left, rgba(125, 179, 139, 0.24), transparent 30rem),
          linear-gradient(180deg, #f7fbf7, var(--bg));
      }

      .page-shell {
        min-height: 100vh;
        padding: 28px 20px 48px;
      }

      .page-head {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 16px;
        margin: 0 auto 18px;
        max-width: 1180px;
      }

      .page-head h1 {
        margin: 0;
        font-size: 1.85rem;
      }

      .mobile-filter-button {
        display: none;
        border: 0;
        border-radius: 999px;
        padding: 12px 18px;
        background: var(--accent);
        color: #fff;
        font-weight: 800;
        cursor: pointer;
      }

      .layout {
        max-width: 1180px;
        margin: 0 auto;
        display: grid;
        grid-template-columns: 288px minmax(0, 1fr);
        gap: 24px;
        align-items: start;
      }

      .mobile-overlay {
        display: none;
      }

      .filter-panel {
        width: 288px;
        position: sticky;
        top: 24px;
        background: var(--card);
        border: 1px solid var(--line);
        border-radius: 24px;
        box-shadow: var(--shadow);
        padding: 20px;
        z-index: 4;
      }

      .filter-panel h2 {
        margin: 0 0 18px;
        font-size: 1.05rem;
      }

      .close-drawer {
        display: none;
      }

      .field-label,
      .section-label {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
        margin: 0 0 10px;
        font-size: 0.84rem;
        color: var(--muted);
        text-transform: uppercase;
        letter-spacing: 0.08em;
        font-weight: 800;
      }

      .search-shell {
        position: relative;
        margin-bottom: 18px;
      }

      .search-shell svg {
        position: absolute;
        left: 12px;
        top: 50%;
        transform: translateY(-50%);
        color: var(--muted);
      }

      .search-shell input {
        width: 100%;
        border: 1px solid var(--line);
        border-radius: 14px;
        padding: 12px 14px 12px 40px;
        font-size: 1rem;
      }

      .pill-row {
        display: flex;
        flex-wrap: wrap;
        gap: 10px;
        margin-bottom: 20px;
      }

      .difficulty-pill {
        border: 1px solid var(--line);
        border-radius: 999px;
        background: #fff;
        color: var(--ink);
        padding: 10px 14px;
        font-weight: 700;
        text-transform: lowercase;
        cursor: pointer;
      }

      .difficulty-pill[aria-pressed="true"] {
        background: var(--accent-soft);
        color: var(--accent);
        border-color: rgba(45, 107, 79, 0.32);
      }

      .slider-wrap {
        margin-bottom: 22px;
      }

      .slider-wrap input[type="range"] {
        width: 100%;
        accent-color: var(--accent);
      }

      .reset-button {
        width: 100%;
        border: 0;
        border-radius: 16px;
        background: linear-gradient(180deg, #254f3c, #193729);
        color: #fff;
        padding: 14px 16px;
        font-weight: 800;
        cursor: pointer;
      }

      .results-card {
        background: rgba(255, 255, 255, 0.72);
        border: 1px solid rgba(220, 229, 222, 0.9);
        border-radius: 28px;
        box-shadow: var(--shadow);
        padding: 20px;
      }

      .results-toolbar {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 16px;
        flex-wrap: wrap;
        margin-bottom: 18px;
      }

      .results-meta {
        display: flex;
        gap: 14px;
        flex-wrap: wrap;
        align-items: center;
      }

      .results-count {
        font-weight: 800;
      }

      .page-state {
        color: var(--muted);
      }

      .toolbar-controls {
        display: flex;
        gap: 10px;
        align-items: center;
        flex-wrap: wrap;
      }

      .toolbar-controls select,
      .toolbar-controls button {
        border: 1px solid var(--line);
        border-radius: 12px;
        padding: 10px 12px;
        background: #fff;
      }

      .toolbar-controls button {
        cursor: pointer;
      }

      .results-grid {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 14px;
      }

      .trail-card {
        background: #fff;
        border: 1px solid var(--line);
        border-radius: 18px;
        padding: 16px;
      }

      .trail-card h3 {
        margin: 0 0 6px;
        font-size: 1rem;
      }

      .trail-card p {
        margin: 0;
        color: var(--muted);
      }

      .trail-meta {
        display: flex;
        justify-content: space-between;
        gap: 8px;
        margin-top: 12px;
        font-size: 0.88rem;
        font-weight: 700;
      }

      .empty-state {
        padding: 24px;
        border-radius: 18px;
        border: 1px dashed var(--line);
        color: var(--muted);
        text-align: center;
      }

      @media (max-width: 800px) {
        .page-head {
          align-items: flex-start;
        }

        .mobile-filter-button {
          display: inline-flex;
          align-items: center;
          justify-content: center;
        }

        .layout {
          grid-template-columns: 1fr;
        }

        .mobile-overlay {
          position: fixed;
          inset: 0;
          display: block;
          background: rgba(13, 24, 18, 0.58);
          opacity: 0;
          pointer-events: none;
          transition: opacity 180ms ease;
          z-index: 3;
        }

        .mobile-overlay[data-open="true"] {
          opacity: 1;
          pointer-events: auto;
        }

        .filter-panel {
          position: fixed;
          inset: 0 0 0 auto;
          height: 100vh;
          width: min(92vw, 340px);
          border-radius: 24px 0 0 24px;
          top: 0;
          transform: translateX(100%);
          transition: transform 220ms ease;
          overflow-y: auto;
        }

        .filter-panel[data-open="true"] {
          transform: translateX(0);
        }

        .close-drawer {
          display: inline-flex;
          align-items: center;
          justify-content: center;
          width: 36px;
          height: 36px;
          border-radius: 999px;
          border: 1px solid var(--line);
          background: #fff;
          cursor: pointer;
        }

        .filter-head {
          display: flex;
          align-items: center;
          justify-content: space-between;
          gap: 12px;
          margin-bottom: 14px;
        }

        .results-grid {
          grid-template-columns: 1fr;
        }
      }
    </style>
  </head>
  <body>
    <div class="page-shell">
      <header class="page-head">
        <div>
          <h1>Trail results</h1>
          <p>Filter the list without leaving the page.</p>
        </div>
        <button class="mobile-filter-button" type="button" aria-label="Open filters">Filters</button>
      </header>

      <div class="mobile-overlay" data-testid="mobile-overlay" data-open="false"></div>

      <div class="layout">
        <aside class="filter-panel" data-testid="filter-panel" data-open="false">
          <div class="filter-head">
            <h2>Filters</h2>
            <button class="close-drawer" type="button" aria-label="Close filters">X</button>
          </div>

          <div class="search-shell">
            <label class="field-label" for="search-input">Search</label>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" aria-hidden="true">
              <path d="M10.5 18a7.5 7.5 0 1 1 0-15 7.5 7.5 0 0 1 0 15Z" stroke="currentColor" stroke-width="2"></path>
              <path d="M16 16 21 21" stroke="currentColor" stroke-width="2" stroke-linecap="round"></path>
            </svg>
            <input id="search-input" type="search" placeholder="Trail name or location..." />
          </div>

          <section>
            <p class="section-label">Difficulty</p>
            <div class="pill-row">
              <button class="difficulty-pill" type="button" aria-pressed="false" data-value="easy">easy</button>
              <button class="difficulty-pill" type="button" aria-pressed="false" data-value="moderate">moderate</button>
              <button class="difficulty-pill" type="button" aria-pressed="false" data-value="hard">hard</button>
              <button class="difficulty-pill" type="button" aria-pressed="false" data-value="expert">expert</button>
            </div>
          </section>

          <section class="slider-wrap">
            <label class="section-label" for="length-slider">
              <span>Length (Max Km)</span>
              <strong data-testid="length-value">50km</strong>
            </label>
            <input id="length-slider" type="range" min="1" max="50" value="50" aria-label="Length (Max Km)" />
          </section>

          <button class="reset-button" type="button">Reset Filters</button>
        </aside>

        <section class="results-card">
          <div class="results-toolbar">
            <div class="results-meta">
              <div class="results-count" data-testid="results-count"></div>
              <div class="page-state" data-testid="page-state"></div>
            </div>

            <div class="toolbar-controls">
              <label>
                <span class="section-label" style="margin-bottom: 4px;">Items per page</span>
                <select aria-label="Items per page">
                  <option value="8">8</option>
                  <option value="12">12</option>
                  <option value="20" selected>20</option>
                </select>
              </label>
              <button type="button" data-action="prev">Previous</button>
              <button type="button" data-action="next">Next</button>
            </div>
          </div>

          <div class="results-grid" data-testid="results-grid"></div>
        </section>
      </div>
    </div>

    <script>
      const trails = [
        { name: "Fern Hollow Loop", location: "Portland", difficulty: "easy", lengthKm: 6 },
        { name: "River Reed Walk", location: "Bend", difficulty: "easy", lengthKm: 8 },
        { name: "Meadow Line", location: "Aspen", difficulty: "easy", lengthKm: 10 },
        { name: "Juniper Shelf", location: "Boise", difficulty: "easy", lengthKm: 11 },
        { name: "Pinebend Track", location: "Missoula", difficulty: "easy", lengthKm: 12 },
        { name: "Lake Echo Path", location: "Tahoe", difficulty: "moderate", lengthKm: 13 },
        { name: "Summit Creek", location: "Denver", difficulty: "moderate", lengthKm: 15 },
        { name: "Sage Basin", location: "Santa Fe", difficulty: "moderate", lengthKm: 17 },
        { name: "Cascade Pass Ridge", location: "Cascade", difficulty: "moderate", lengthKm: 18 },
        { name: "Cedar Shore Run", location: "Seattle", difficulty: "moderate", lengthKm: 19 },
        { name: "Alpine Lake Loop", location: "Leavenworth", difficulty: "moderate", lengthKm: 20 },
        { name: "Maple View", location: "Salem", difficulty: "moderate", lengthKm: 22 },
        { name: "Granite Spine", location: "Moab", difficulty: "hard", lengthKm: 24 },
        { name: "Timber Notch", location: "Jackson", difficulty: "hard", lengthKm: 26 },
        { name: "Red Peak Traverse", location: "Bishop", difficulty: "hard", lengthKm: 28 },
        { name: "North Cascade Traverse", location: "Cascade", difficulty: "hard", lengthKm: 30 },
        { name: "Glacier Window", location: "Anchorage", difficulty: "hard", lengthKm: 32 },
        { name: "Obsidian Crest", location: "Mammoth", difficulty: "hard", lengthKm: 34 },
        { name: "Skyline Teeth", location: "Telluride", difficulty: "expert", lengthKm: 36 },
        { name: "Eagle Crown Push", location: "Bozeman", difficulty: "expert", lengthKm: 39 },
        { name: "High Talus Route", location: "Boulder", difficulty: "expert", lengthKm: 42 },
        { name: "Icefield Ladder", location: "Banff", difficulty: "expert", lengthKm: 45 },
        { name: "Storm Pass Chain", location: "Jackson", difficulty: "expert", lengthKm: 47 },
        { name: "Raven Horn Circuit", location: "Durango", difficulty: "expert", lengthKm: 49 }
      ];

      const state = {
        query: "",
        difficulty: "",
        maxKm: 50,
        offset: 0,
        limit: 20
      };

      const filterPanel = document.querySelector('[data-testid="filter-panel"]');
      const overlay = document.querySelector('[data-testid="mobile-overlay"]');
      const openButton = document.querySelector('.mobile-filter-button');
      const closeButton = document.querySelector('.close-drawer');
      const searchInput = document.getElementById('search-input');
      const difficultyButtons = [...document.querySelectorAll('.difficulty-pill')];
      const lengthSlider = document.getElementById('length-slider');
      const lengthValue = document.querySelector('[data-testid="length-value"]');
      const resetButton = document.querySelector('.reset-button');
      const resultsCount = document.querySelector('[data-testid="results-count"]');
      const pageState = document.querySelector('[data-testid="page-state"]');
      const resultsGrid = document.querySelector('[data-testid="results-grid"]');
      const limitSelect = document.querySelector('select[aria-label="Items per page"]');
      const prevButton = document.querySelector('[data-action="prev"]');
      const nextButton = document.querySelector('[data-action="next"]');

      function setDrawer(open) {
        filterPanel.dataset.open = open ? "true" : "false";
        overlay.dataset.open = open ? "true" : "false";
      }

      function normalize(text) {
        return text.trim().toLowerCase();
      }

      function filteredTrails() {
        return trails.filter((trail) => {
          const query = normalize(state.query);
          const matchesText = !query || `${trail.name} ${trail.location}`.toLowerCase().includes(query);
          const matchesDifficulty = !state.difficulty || trail.difficulty === state.difficulty;
          const matchesLength = trail.lengthKm <= state.maxKm;
          return matchesText && matchesDifficulty && matchesLength;
        });
      }

      function renderTrails() {
        const filtered = filteredTrails();
        const slice = filtered.slice(state.offset, state.offset + state.limit);

        resultsCount.textContent = `${filtered.length} trail results`;
        pageState.textContent = `Offset ${state.offset} · Limit ${state.limit}`;

        prevButton.disabled = state.offset === 0;
        nextButton.disabled = state.offset + state.limit >= filtered.length;

        if (slice.length === 0) {
          resultsGrid.innerHTML = '<div class="empty-state">No trails match these filters yet.</div>';
          return;
        }

        resultsGrid.innerHTML = slice.map((trail) => `
          <article class="trail-card">
            <h3>${trail.name}</h3>
            <p>${trail.location}</p>
            <div class="trail-meta">
              <span>${trail.difficulty}</span>
              <span>${trail.lengthKm}km</span>
            </div>
          </article>
        `).join("");
      }

      function applyFilters() {
        state.offset = 0;
        renderTrails();
      }

      searchInput.addEventListener('input', () => {
        state.query = searchInput.value;
        applyFilters();
      });

      difficultyButtons.forEach((button) => {
        button.addEventListener('click', () => {
          const value = button.dataset.value;
          state.difficulty = state.difficulty === value ? "" : value;
          difficultyButtons.forEach((pill) => {
            pill.setAttribute('aria-pressed', String(pill.dataset.value === state.difficulty));
          });
          applyFilters();
        });
      });

      lengthSlider.addEventListener('input', () => {
        state.maxKm = Number(lengthSlider.value);
        lengthValue.textContent = `${state.maxKm}km`;
        applyFilters();
      });

      resetButton.addEventListener('click', () => {
        state.query = "";
        state.difficulty = "";
        state.maxKm = 50;
        state.offset = 0;
        state.limit = state.limit || 20;
        searchInput.value = "";
        lengthSlider.value = "50";
        lengthValue.textContent = "50km";
        difficultyButtons.forEach((pill) => pill.setAttribute('aria-pressed', 'false'));
        renderTrails();
      });

      limitSelect.addEventListener('change', () => {
        state.limit = Number(limitSelect.value);
        state.offset = 0;
        renderTrails();
      });

      prevButton.addEventListener('click', () => {
        state.offset = Math.max(0, state.offset - state.limit);
        renderTrails();
      });

      nextButton.addEventListener('click', () => {
        const filtered = filteredTrails();
        const nextOffset = state.offset + state.limit;
        if (nextOffset < filtered.length) {
          state.offset = nextOffset;
          renderTrails();
        }
      });

      openButton.addEventListener('click', () => setDrawer(true));
      closeButton.addEventListener('click', () => setDrawer(false));
      overlay.addEventListener('click', () => setDrawer(false));

      renderTrails();
    </script>
  </body>
</html>
EOF
