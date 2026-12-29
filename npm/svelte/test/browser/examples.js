import { mount, tick } from "svelte"
import envelope from "../fixtures/upstream-reporting/envelope.json"
import cases from "../fixtures/upstream-reporting/qualified/cases.json"

const accepted = cases.filter(
  ({ accept, name }) =>
    accept &&
    (name.startsWith("kind-") ||
      ["scalar-values-and-null", "max-fields-exact", "max-cell-bytes-exact"].includes(name)),
)

/** The producer corpus is full width, so also place its panels in quarter-width columns. */
const columns = structuredClone(envelope)
columns.definition.layout = {
  ...columns.definition.layout,
  columns: 12,
  spans: Object.fromEntries(columns.definition.panels.map(({ id }) => [id, 3])),
}
for (const panel of columns.definition.panels)
  panel.description = `${panel.description} Counts include every category recorded during the period.`

const examples = [
  { name: "mixed-states", value: envelope },
  { name: "quarter-width-columns", value: columns },
  ...accepted,
]

// Hosts load this entrypoint on demand, so the examples do too.
const { decodeReportEnvelope, PortableReport } = await import("../../src/reporting/index.ts")
for (const { name, value } of examples) {
  const target = document.createElement("section")
  target.setAttribute("aria-label", name)
  document.querySelector("main").append(target)
  mount(PortableReport, { target, props: { envelope: decodeReportEnvelope(value) } })
}
await tick()
document.documentElement.dataset.ready = "true"
