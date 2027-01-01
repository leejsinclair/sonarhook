.PHONY: test test-one
test:
	@command -v bats >/dev/null || { echo "bats not found on PATH; install it first" >&2; exit 1; }
	bats -r --allow-empty-suite tests

test-one:
	@command -v bats >/dev/null || { echo "bats not found on PATH; install it first" >&2; exit 1; }
	bats -r --allow-empty-suite tests --filter "$(SELECT)"
