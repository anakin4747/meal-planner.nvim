.PHONY: test dev

TERM_CMD = st -e
LOG ?=

test:
	-./scripts/cqfd/cqfd exec nvim --headless -c "PlenaryBustedDirectory tests {minimal_init = 'tests/minimal_init.lua'}"

dev:
	-$(TERM_CMD) ./scripts/cqfd/cqfd exec nvim --noplugin -u tests/minimal_init.lua $(if $(LOG),-V1$(LOG))
