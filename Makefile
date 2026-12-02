.DEFAULT_GOAL := npm-check
.PHONY: npm-check npm-sync npm-update

npm-check:
	python3 npm/sync.py --check

npm-sync:
	python3 npm/sync.py

npm-update:
	python3 npm/sync.py --update
