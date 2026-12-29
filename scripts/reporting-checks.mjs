import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { fileURLToPath } from "node:url"

const axeSource = readFileSync(fileURLToPath(import.meta.resolve("axe-core/axe.min.js")), "utf8")

/** Open every "View as table" alternative so its rows take part in the checks. */
export async function openReportTables(page) {
  const toggles = page.locator('.pa-report-panel button[aria-controls][aria-expanded="false"]')
  while (await toggles.count()) await toggles.first().click()
}

/**
 * Follow each rendered text box through its clipping ancestors. Text outside an
 * ancestor's scrollable area cannot be reached by any reader.
 */
export async function assertReportingLayout(page, label) {
  const result = await page.evaluate(() => {
    const tolerance = 1
    const name = (element) => element.className?.baseVal ?? element.className ?? element.tagName
    const box = (element) => {
      const { left, top, width, height } = element.getBoundingClientRect()
      if (!(element instanceof HTMLElement))
        return { left, top, right: left + width, bottom: top + height }
      const x = left + element.clientLeft
      const y = top + element.clientTop
      return { left: x, top: y, right: x + element.clientWidth, bottom: y + element.clientHeight }
    }
    const clippedBy = (rect, start) => {
      let { left, top, right, bottom } = rect
      for (let node = start; node && node !== document.body; node = node.parentElement) {
        const style = getComputedStyle(node)
        const contained =
          /paint|content|strict/.test(style.contain) || style.contentVisibility !== "visible"
        const axes = [
          [style.overflowX, "left", "right", node.scrollLeft, node.scrollWidth],
          [style.overflowY, "top", "bottom", node.scrollTop, node.scrollHeight],
        ]
        if (style.display === "inline" || style.display === "contents") continue
        const visible = box(node)
        const target = { left, top, right, bottom }
        for (const [overflow, start, end, offset, extent] of axes) {
          if (overflow === "visible" && !contained) continue
          const scrolls = overflow === "auto" || overflow === "scroll"
          const from = scrolls ? visible[start] - offset : visible[start]
          const to = scrolls ? from + extent : visible[end]
          if (target[start] < from - tolerance || target[end] > to + tolerance) return name(node)
          if (scrolls) {
            target[start] = visible[start]
            target[end] = visible[end]
          }
        }
        ;({ left, top, right, bottom } = target)
      }
      return left < -tolerance || right > innerWidth + tolerance ? "the viewport" : undefined
    }

    const clipped = []
    const splitWords = []
    let checked = 0
    for (const report of document.querySelectorAll(".pa-report")) {
      const walker = document.createTreeWalker(report, NodeFilter.SHOW_TEXT)
      for (let node = walker.nextNode(); node; node = walker.nextNode()) {
        const element = node.parentElement
        const text = node.textContent.trim()
        if (!text || !element.checkVisibility({ visibilityProperty: true })) continue
        checked++
        const range = document.createRange()
        range.selectNodeContents(node)
        for (const rect of range.getClientRects()) {
          const ancestor = clippedBy(rect, element)
          if (!ancestor) continue
          clipped.push({ text: text.slice(0, 60), ancestor })
          break
        }
        for (const { 0: word, index } of node.textContent.matchAll(/[\p{L}\p{N}.,:]+/gu)) {
          range.setStart(node, index)
          range.setEnd(node, index + word.length)
          const fragments = [...range.getClientRects()].filter(({ width }) => width > 0)
          const lines = new Set(fragments.map(({ top }) => Math.round(top))).size
          const width = fragments.reduce((sum, fragment) => sum + fragment.width, 0)
          // 14rem is the narrowest column that may break a longer token.
          if (lines > 1 && width <= 14 * 16) splitWords.push({ word, lines, in: name(element) })
        }
      }
    }

    const regions = [...document.querySelectorAll(".pa-report-table-wrap")]
      .filter((region) => region.checkVisibility())
      .map((region) => {
        const panel = region.closest(".pa-report-panel")
        const style = getComputedStyle(panel)
        const inner = box(panel)
        const outer = region.getBoundingClientRect()
        return {
          name: region.getAttribute("aria-label"),
          width: Math.round(outer.width),
          panel: Math.round(panel.getBoundingClientRect().width),
          // A cell wider than the region would need scrolling to read a single value.
          widestCell: Math.round(
            Math.max(
              ...[...region.querySelectorAll("th, td")].map(
                (cell) => cell.getBoundingClientRect().width,
              ),
            ),
          ),
          insidePanel:
            outer.left >= inner.left + parseFloat(style.paddingLeft) - tolerance &&
            outer.right <= inner.right - parseFloat(style.paddingRight) + tolerance,
        }
      })
    return { checked, clipped, splitWords, regions, page: document.documentElement.scrollWidth }
  })

  assert.ok(result.checked > 0, `${label}: no report text checked`)
  assert.deepEqual(result.clipped, [], `${label}: report text outside its reachable area`)
  assert.deepEqual(
    result.regions.filter(({ insidePanel }) => !insidePanel),
    [],
    `${label}: table regions wider than their panel`,
  )
  assert.deepEqual(
    result.regions.filter(({ width, widestCell }) => widestCell > width + 1),
    [],
    `${label}: table cells wider than their scroll region`,
  )
  assert.deepEqual(result.splitWords, [], `${label}: words broken across lines`)
  assert.ok(result.page <= page.viewportSize().width + 1, `${label}: page scrolls horizontally`)
  return result
}

/** Tab to every overflowing table region, then scroll it with the keyboard to its last column. */
export async function assertReportingTableKeyboard(page, label) {
  const regions = page.locator(".pa-report-table-wrap:visible")
  let scrolled = 0
  for (let index = 0; index < (await regions.count()); index++) {
    const region = regions.nth(index)
    if (!(await region.evaluate((element) => element.scrollWidth > element.clientWidth + 1)))
      continue
    await region.focus()
    await page.keyboard.press("Shift+Tab")
    await page.keyboard.press("Tab")
    const element = await region.elementHandle()
    assert.ok(
      await element.evaluate((node) => node === document.activeElement),
      `${label}: overflowing table region ${index} is not a tab stop`,
    )
    await page.keyboard.press("ArrowRight")
    await page
      .waitForFunction((node) => node.scrollLeft > 0, element, { timeout: 2_000 })
      .catch(() => assert.fail(`${label}: table region ${index} ignores the arrow keys`))
    const lastColumn = await element.evaluate((node) => {
      node.scrollTo({ left: node.scrollWidth, behavior: "instant" })
      const cell = node.querySelector("tr:last-child > :last-child").getBoundingClientRect()
      return { cell: cell.right, region: node.getBoundingClientRect().right }
    })
    assert.ok(
      lastColumn.cell <= lastColumn.region + 1,
      `${label}: table region ${index} cannot scroll to its last column`,
    )
    await element.evaluate((node) => node.scrollTo({ left: 0, behavior: "instant" }))
    scrolled++
  }
  return scrolled
}

/**
 * Require axe to decide the contrast of all report text, chart tick labels included.
 *
 * Axe compares a text box with the painted ancestor behind it. A table region
 * without a surface color is painted by an ancestor outside its scroll area, so
 * axe abstains on cells scrolled beyond that ancestor. Those cells are scrolled
 * into view and scanned again; `rescanned` counts them. Anything else that axe
 * leaves undecided fails.
 */
export async function assertReportingContrast(page, label) {
  if (!(await page.evaluate(() => "axe" in window))) await page.evaluate(axeSource)
  const result = await page.evaluate(async () => {
    const scan = async (context) => {
      const { passes, violations, incomplete } = await window.axe.run(context, {
        runOnly: ["color-contrast"],
        elementRef: true,
      })
      const nodes = (rules) => rules.flatMap((rule) => rule.nodes)
      return {
        passes: nodes(passes),
        violations: nodes(violations),
        incomplete: nodes(incomplete),
      }
    }
    const { passes, violations, incomplete } = await scan(".pa-report")
    const undecided = []
    let rescanned = 0
    for (const node of incomplete) {
      const region = node.element.closest(".pa-report-table-wrap")
      const text = node.element.getBoundingClientRect()
      const visible = region?.getBoundingClientRect()
      if (!region || (text.left >= visible.left && text.right <= visible.right)) {
        undecided.push(node)
        continue
      }
      node.element.scrollIntoView({ block: "nearest", inline: "center", behavior: "instant" })
      const again = await scan(node.element)
      region.scrollTo({ left: 0, behavior: "instant" })
      passes.push(...again.passes)
      violations.push(...again.violations)
      undecided.push(...again.incomplete)
      rescanned++
    }

    const describe = ({ element, any }) => ({
      text: element.textContent.trim().slice(0, 60),
      reason: any[0]?.data?.messageKey ?? "contrast",
      contrast: any[0]?.data?.contrastRatio,
    })
    const passed = new Set(passes.map(({ element }) => element))
    const ticks = [...document.querySelectorAll(".pa-report .lc-axis-tick-label")].filter(
      (element) => element.checkVisibility({ visibilityProperty: true }),
    )
    return {
      rescanned,
      passed: passed.size,
      ticks: ticks.length,
      lowest: Math.min(...passes.map(({ any }) => any[0].data.contrastRatio)),
      violations: violations.map(describe),
      undecided: undecided.map(describe),
      uncheckedTicks: ticks
        .filter((element) => !passed.has(element))
        .map((element) => element.textContent.trim()),
    }
  })
  assert.deepEqual(result.violations, [], `${label}: text contrast violations`)
  assert.deepEqual(result.undecided, [], `${label}: undecided text contrast`)
  assert.deepEqual(result.uncheckedTicks, [], `${label}: chart tick labels left out of the check`)
  assert.ok(result.ticks > 0 && result.passed > result.ticks, `${label}: too little text checked`)
  return result
}
