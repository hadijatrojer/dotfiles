SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := all

PYTHON ?= python3
PYTHON_SCRIPTS := sway/.config/sway/scripts/preset-width \
	sway/.config/sway/scripts/set-audio-output
SHELL_PATHS := '*.sh' .envrc scripts/cider-watchdog \
	'scripts/.local/share/luciole/scripts/*' \
	'sway/.config/sway/scripts/*' $(addprefix :!,$(PYTHON_SCRIPTS))
ZSH_PATHS := '*.zsh' 'zsh/.zshrc' 'zsh/.zshenv'

PYTHON_FILES = git ls-files -z -- '*.py' $(PYTHON_SCRIPTS) ':!nautilus/**'
SHELL_FILES = git ls-files -z -- $(SHELL_PATHS)
NIX_FILES = git ls-files -z -- '*.nix'

.PHONY: all check-all test lint format-check format npm-check npm-sync npm-update

all: test lint format-check

check-all: all

test:
	$(PYTHON) -m unittest discover -s tests

lint:
	$(PYTHON_FILES) | xargs -0r ruff check --isolated --select E4,E7,E9,F,I
	$(PYTHON_FILES) | xargs -0r ty check
	$(SHELL_FILES) | xargs -0r -n 1 bash -n
	$(SHELL_FILES) | xargs -0r shellcheck -s bash -x -P SCRIPTDIR -P fedora --severity=warning
	git ls-files -z -- $(ZSH_PATHS) | xargs -0r -n 1 zsh -n

format-check:
	$(PYTHON_FILES) | xargs -0r ruff format --isolated --check
	$(SHELL_FILES) | xargs -0r shfmt -i 2 -d
	$(NIX_FILES) | xargs -0r nixfmt --check

format:
	$(PYTHON_FILES) | xargs -0r ruff check --isolated --select I --fix
	$(PYTHON_FILES) | xargs -0r ruff format --isolated
	$(SHELL_FILES) | xargs -0r shfmt -i 2 -w
	$(NIX_FILES) | xargs -0r nixfmt

npm-check:
	$(PYTHON) npm/sync.py --check

npm-sync:
	$(PYTHON) npm/sync.py

npm-update:
	$(PYTHON) npm/sync.py --update
