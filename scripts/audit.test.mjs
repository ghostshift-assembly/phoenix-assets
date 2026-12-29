import assert from "node:assert/strict"
import { spawnSync } from "node:child_process"
import test from "node:test"
import { fileURLToPath } from "node:url"

const script = fileURLToPath(new URL("audit.mjs", import.meta.url))
const audit = (command, env = {}) =>
  spawnSync(process.execPath, [script, ...command], {
    encoding: "utf8",
    env: { ...process.env, GITHUB_ACTIONS: "", STRICT_AUDIT: "", ...env },
  })
const finding = [process.execPath, "-e", "console.log('CVE-0000-0000'); process.exitCode = 3"]

test("audit findings are printed as warnings without failing", () => {
  const { status, stdout } = audit(finding)
  assert.equal(status, 0)
  assert.match(stdout, /^CVE-0000-0000$/m)
  assert.match(stdout, /^warning: .* exited with status 3\./m)
  assert.match(audit(finding, { GITHUB_ACTIONS: "true" }).stdout, /^::warning::/m)
})

test("strict audits keep the audit's exit status", () => {
  const { status, stdout, stderr } = audit(finding, { STRICT_AUDIT: "1" })
  assert.equal(status, 3)
  assert.match(stdout, /CVE-0000-0000/)
  assert.match(stderr, /exited with status 3/)
})

test("a clean audit adds no warning", () => {
  const { status, stdout } = audit([process.execPath, "-e", "console.log('clean')"])
  assert.equal(status, 0)
  assert.equal(stdout, "clean\n")
})

test("an audit that cannot start fails", () => {
  assert.notEqual(audit(["phoenix-assets-missing-audit"]).status, 0)
})
