import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { cpSync, existsSync, mkdtempSync, readFileSync, rmSync } from "node:fs"
import { createServer } from "node:http"
import { tmpdir } from "node:os"
import { extname, join, resolve, sep } from "node:path"
import { after, before, test } from "node:test"
import { fileURLToPath } from "node:url"
import { chromium } from "@playwright/test"
import {
  assertReportingContrast,
  assertReportingLayout,
  assertReportingTableKeyboard,
  openReportTables,
} from "./reporting-checks.mjs"

const svelte =
  process.env.PHOENIX_ASSETS_REPORTING_CONSUMER ??
  fileURLToPath(new URL("../npm/svelte", import.meta.url))
const application = mkdtempSync(join(tmpdir(), "phoenix-assets-reporting-"))
const contentTypes = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css" }
let server
let browser

before(async () => {
  execFileSync(
    join(svelte, "node_modules/.bin/vite"),
    [
      "build",
      ...["--config", join(svelte, "test/browser/vite.config.mjs")],
      ...["--outDir", application, "--emptyOutDir", "--logLevel", "error"],
    ],
    { cwd: svelte, stdio: "inherit" },
  )
  if (process.env.PHOENIX_ASSETS_REPORTING_CONSUMER)
    cpSync(application, join(svelte, "dist"), { recursive: true })
  server = createServer((request, response) => {
    const { pathname } = new URL(request.url, "http://localhost")
    const file = resolve(application, `.${pathname === "/" ? "/index.html" : pathname}`)
    if (!file.startsWith(application + sep) || !existsSync(file)) {
      response.writeHead(404).end()
      return
    }
    response.setHeader("content-type", contentTypes[extname(file)] ?? "application/octet-stream")
    response.end(readFileSync(file))
  })
  await new Promise((done) => server.listen(0, "127.0.0.1", done))
  browser = await chromium.launch({ headless: true })
})

after(async () => {
  await browser?.close()
  if (server) await new Promise((done) => server.close(done))
  rmSync(application, { recursive: true, force: true })
})

const hostTokens = `body {
  background: #0f172a;
  color: #f8fafc;
  --pa-report-surface: #0f172a;
  --pa-report-foreground: #f8fafc;
  --pa-report-muted: #cbd5e1;
  --pa-report-border: #64748b;
}`

for (const width of [320, 1280]) {
  for (const theme of ["light", "dark", "host tokens"]) {
    const label = `${width}px ${theme}`
    const openExamples = async (t) => {
      const page = await browser.newPage({
        viewport: { width, height: 900 },
        colorScheme: theme === "dark" ? "dark" : "light",
      })
      t.after(() => page.close())
      const failures = []
      page.on("pageerror", (error) => failures.push(error.message))
      page.on("console", (message) => {
        if (message.type() === "error") failures.push(message.text())
      })
      t.after(() => assert.deepEqual(failures, [], label))
      await page.goto(`http://127.0.0.1:${server.address().port}/`)
      if (theme === "host tokens") await page.addStyleTag({ content: hostTokens })
      await page.locator("html[data-ready]").waitFor({ state: "attached" })
      return page
    }

    test(`${label}: report text and tables are reachable`, async (t) => {
      const page = await openExamples(t)
      for (const kind of ["bar", "heatmap"]) {
        const mark = page.locator(`section[aria-label="kind-${kind}"] .lc-rect`).first()
        const bounds = await mark.boundingBox()
        assert.ok(bounds?.width > 0 && bounds.height > 0, `${label}: missing ${kind} mark`)
      }
      await assertReportingLayout(page, `${label}, charts`)
      await openReportTables(page)
      const { regions } = await assertReportingLayout(page, `${label}, tables`)
      const scrolled = await assertReportingTableKeyboard(page, label)
      t.diagnostic(`${regions.length} table regions checked, ${scrolled} scrolled by keyboard`)
      assert.ok(scrolled > 0, `${label}: no example table needed its scroll region`)
    })

    test(`${label}: axe decides the contrast of all report text`, async (t) => {
      const page = await openExamples(t)
      for (const view of ["charts", "tables"]) {
        if (view === "tables") await openReportTables(page)
        const result = await assertReportingContrast(page, `${label}, ${view}`)
        t.diagnostic(
          `${view}: ${result.passed} passes, ${result.ticks} tick labels, lowest ratio ${result.lowest}, ${result.rescanned} scrolled cells rescanned`,
        )
        if (theme === "host tokens")
          assert.equal(
            result.rescanned,
            0,
            `${label}, ${view}: an opaque surface token must cover scrolled cells`,
          )
      }
    })
  }
}
