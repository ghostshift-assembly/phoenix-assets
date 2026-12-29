// Run a dependency audit without letting third-party advisories block the gate.
// The audit still runs and prints its findings; a finding becomes a warning.
// STRICT_AUDIT=1 keeps the audit's own exit status for release qualification.
//
// Run: node scripts/audit.mjs mix deps.audit (wired into `mix check`)
import { spawnSync } from "node:child_process"

const [command, ...args] = process.argv.slice(2)
if (!command) throw new Error("usage: node scripts/audit.mjs <command> [arguments]")

const { error, signal, status } = spawnSync(command, args, { stdio: "inherit" })
if (error) throw error
if (signal) throw new Error(`${command} stopped by ${signal}`)

if (status !== 0) {
  const audit = [command, ...args].join(" ")
  const message = `${audit} exited with status ${status}. Review the findings or error above.`
  if (process.env.STRICT_AUDIT === "1") {
    console.error(message)
    process.exit(status)
  }
  // GitHub lifts a line that starts with ::warning:: into the run summary.
  const prefix = process.env.GITHUB_ACTIONS === "true" ? "::warning::" : "warning: "
  console.log(`\n${prefix}${message} Dependency audits do not fail this gate.`)
}
