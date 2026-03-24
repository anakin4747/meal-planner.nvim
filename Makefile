.PHONY: test dev

test:
	nix develop --command nvim --headless -c "PlenaryBustedDirectory tests {minimal_init = 'tests/minimal_init.lua'}"

dev:
	nix develop --command nvim --noplugin -u tests/minimal_init.lua
