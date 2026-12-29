// UTF-8 byte order is scalar order for valid Unicode strings. Comparing
// UTF-16 code units would put supplementary characters before U+E000.
export function compareUtf8(left: string, right: string): number {
  if (left === right) return 0
  const length = Math.min(left.length, right.length)
  for (let offset = 0; offset < length; ) {
    const a = left.codePointAt(offset) ?? 0
    const b = right.codePointAt(offset) ?? 0
    if (a !== b) return a - b
    offset += a > 0xffff ? 2 : 1
  }
  return left.length - right.length
}
