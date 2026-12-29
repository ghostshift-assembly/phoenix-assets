import { svelte } from "@sveltejs/vite-plugin-svelte"

/** Builds the report examples that `scripts/reporting-browser.test.mjs` opens in Chromium. */
export default {
  root: import.meta.dirname,
  plugins: [svelte({ configFile: false })],
}
