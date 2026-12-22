.PHONY: sync check dry-run setup install update-sources update-vendored

# Optional private work layer. It exists only on the work Mac; when it's
# missing, only the public base in .rulesync/ is generated.
WORK_LAYER := $(HOME)/Vaults/work/.rulesync

GENERATE_FLAGS := -g --input-roots .rulesync $(WORK_LAYER)

# The work Mac uses Claude Code only, and takes its MCP servers from the work
# layer. Elsewhere, rulesync.jsonc decides, and MCP config is never touched.
ifneq ($(wildcard $(WORK_LAYER)/.),)
GENERATE_FLAGS += -t claudecode -f rules,commands,subagents,skills,mcp
endif

# Fetch declarative skill sources from rulesync.jsonc at their locked refs
install:
	rulesync install

# Bump declarative sources to their latest upstream commit and update rulesync.lock
update-sources:
	rulesync install --update

sync: install
	rulesync generate $(GENERATE_FLAGS)

check:
	rulesync install --frozen
	rulesync generate $(GENERATE_FLAGS) --check

dry-run: install
	rulesync generate $(GENERATE_FLAGS) --dry-run

setup:
	chmod +x setup.sh && ./setup.sh

update-vendored:
	chmod +x scripts/update-vendored.sh && ./scripts/update-vendored.sh
