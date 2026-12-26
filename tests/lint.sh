#!/usr/bin/env sh
# Tests for scripts/lint.sh itself, on a one-skill fixture repo. Offline.
# Run by CI (.github/workflows/lint.yml); lint only auto-runs tests named after a skill.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"

r="$tmp/repo"
mkdir -p "$r/scripts" "$r/skills/demo/references" "$r/tests"
cp "$root/scripts/lint.sh" "$r/scripts/"
printf '# demo\n' > "$r/tests/demo.md"
printf 'notes\n' > "$r/skills/demo/references/notes.md"

# write_skill <description line> <metadata block>
write_skill() {
  printf -- '---\nname: demo\n%s\nlicense: MIT\n%s\n---\n\n# Demo\n' "$1" "$2" > "$r/skills/demo/SKILL.md"
}
desc='description: Use when testing lint.'
meta() { printf 'metadata:\n  category: %s\n  version: %s' "$1" "$2"; }
write_skill "$desc" "$(meta engineering 1.0.0)"

lint() { (cd "$r" && LINT_BASE="${base:-HEAD}" ./scripts/lint.sh "$@"); }
git_r() { git -C "$r" -c user.name=t -c user.email=t@example.com "$@"; }

expect_has "stale: missing marketplace fails" 1 "marketplace.json: out of date" lint
expect_has "write-marketplace passes" 0 "0 error(s)" lint --write-marketplace
expect_has "fresh marketplace passes" 0 "0 error(s)" lint

git_r init -q && git_r add -A && git_r commit -qm base

base=nowhere
expect_has "no merge-base: warns, skips" 0 "version-bump check skipped" lint
base=HEAD

printf 'more\n' >> "$r/skills/demo/references/notes.md"
expect_has "changed without bump fails" 1 "metadata.version is still 1.0.0; bump it" lint
write_skill "$desc" "$(meta engineering 1.0.1)"
expect_has "stale: version bump without regenerating fails" 1 "out of date" lint
expect_has "bump + write-marketplace passes" 0 "0 error(s)" lint --write-marketplace

write_skill "$desc" "$(printf 'metadata:\n  version: 1.0.1')"
expect_has "missing category fails" 1 "metadata.category is None" lint
write_skill "$desc" "$(meta engineering v1)"
expect_has "malformed version fails" 1 "metadata.version is 'v1'" lint

write_skill 'description: "Use when \"quoted\" text appears."' "$(meta engineering 1.0.1)"
lint --write-marketplace >/dev/null 2>&1 || true
expect "double-quoted escapes are decoded" 0 'Use when "quoted" text appears.' \
  python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["plugins"][0]["description"])' "$r/.claude-plugin/marketplace.json"

long=$(printf '%0483d' 0)  # "Use when testing " + 483 + "." = 501 chars
write_skill "description: Use when testing — $long" "$(meta engineering 1.0.1)"
lint --write-marketplace >/dev/null 2>&1 || true
expect "plugin description stops at the first dash" 0 'Use when testing.' \
  python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["plugins"][0]["description"])' "$r/.claude-plugin/marketplace.json"
write_skill "description: Use when testing $long" "$(meta engineering 1.0.1)"
expect_has "plugin description over 500 chars fails" 1 "is 501 chars (max 500)" lint
write_skill "description:" "$(meta engineering 1.0.1)"
expect_has "empty description is reported" 1 "description is empty" lint

finish
