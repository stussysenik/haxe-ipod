#!/bin/sh
# verify.sh — the cumulative gate suite. Exits non-zero on any failure.
# Order matters: repository shape and record integrity run first, because a
# misfiled script or a drifted board is cheaper to find than a failing
# subsystem. Each section prints what it did NOT prove, as a literal
# "NOT PROVEN" line, so a green run cannot be read as implying more than it
# tested.

set -u
cd "$(dirname "$0")"

FAILURES=0
NOT_PROVEN=""

section() {
	printf '\n== %s ==\n' "$1"
}

fail() {
	printf 'FAIL: %s\n' "$1"
	FAILURES=$((FAILURES + 1))
}

pass() {
	printf 'pass: %s\n' "$1"
}

# ── 1. repository shape ────────────────────────────────────────────────

section "repository shape"

# The Compile-Everywhere Law: zero #if and zero untyped in src/core.
if grep -rn '^#if\|#elseif\|#else\b\|#end' src/core >/dev/null 2>&1; then
	fail "src/core contains a conditional compilation branch (#if/#else/#end) — the compile-everywhere law is broken"
else
	pass "src/core has no #if branches"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: shape: a #if inside a string literal or comment would slip past the grep; the check is lexical, not parsed"

if grep -rn 'untyped' src/core >/dev/null 2>&1; then
	fail "src/core contains 'untyped' — Dynamic/untyped are FFI-boundary tools only"
else
	pass "src/core has no 'untyped'"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: shape: 'Dynamic' in src/core is not checked here; it is allowed at the JSON boundary only (see Persistence.hx)"

# bin/ must be gitignored — generated output is never a source of truth.
if git check-ignore -q bin 2>/dev/null; then
	pass "bin/ is gitignored"
else
	fail "bin/ is not gitignored — generated output must never be tracked"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: shape: gitignore lines for other generated dirs (www/app.js) are not re-checked"

# No stray languages: the tree is sh + Haxe; node/pnpm and its test files
# (.ts under test/, playwright config) are legal test-time only.
STRAY=$(find . -type f \
	-not -path './node_modules/*' -not -path './.git/*' -not -path './.toolchain/*' \
	-not -path './bin/*' -not -path './build/*' -not -path './www/*' -not -path './.haxelib/*' \
	-not -path './test/*' -not -name 'playwright.config.ts' \
	\( -name '*.py' -o -name '*.rb' -o -name '*.go' -o -name '*.rs' -o -name '*.ts' -o -name '*.tsx' -o -name '*.jsx' \) 2>/dev/null)
if [ -n "$STRAY" ]; then
	fail "stray language files found (sh + Haxe only, node is test-time): $STRAY"
else
	pass "no stray language files"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: shape: only the listed extensions are checked; a .pl/.lua/etc would not be caught
NOT PROVEN: shape: test/ is exempt because Playwright specs are test-time node, never shipped"

# ── 2. record integrity ────────────────────────────────────────────────

section "record integrity"

haxe -cp tasks --run Records --check
if [ $? -eq 0 ]; then
	pass "Records --check"
else
	fail "Records --check (see output above)"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: records: score-line dates are compared for equality with the ledgers' own counts, not against today's date"

# ── 3. build ───────────────────────────────────────────────────────────

section "build"

make build >/dev/null
if [ $? -eq 0 ]; then
	pass "make build"
else
	fail "make build (run 'make build' for the compiler output)"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: build: web bundle compiles, but no browser was opened; visual correctness is the user's REVIEW sitting"

# ── 4. core tests on three backends ────────────────────────────────────

section "core tests (three backends)"

make test >/dev/null
if [ $? -eq 0 ]; then
	pass "make test (interp + node + hashlink agree)"
else
	fail "make test (run 'make test' for the per-target output)"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: tests: on this host target 3 runs as HL/C native, not the HL JIT VM (no arm64 build); VM parity is unproven"

# ── 5. lint ────────────────────────────────────────────────────────────

section "lint"

make lint >/dev/null
if [ $? -eq 0 ]; then
	pass "make lint"
else
	fail "make lint (run 'make lint' for the checkstyle output)"
fi
NOT_PROVEN="$NOT_PROVEN
NOT PROVEN: lint: checkstyle severity INFO is not asserted; only WARNING+ violations fail"

# ── verdict ────────────────────────────────────────────────────────────

printf '%s\n' "$NOT_PROVEN" | sed '/^$/d' | while IFS= read -r line; do
	printf '%s\n' "$line"
done

printf '\n'
if [ "$FAILURES" -eq 0 ]; then
	printf 'ALL GATES PASSED\n'
	exit 0
else
	printf 'SOME GATES FAILED (%s)\n' "$FAILURES"
	exit 1
fi
