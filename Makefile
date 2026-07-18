# haxe-ipod — build, test, and validation entry points.
# The toolchain is project-local (.toolchain/, populated by `make bootstrap`);
# these exports mirror scripts/env.sh so no global install is required.

ROOT       := $(shell pwd)
HAXE_ROOT  := $(ROOT)/.toolchain/haxe-4.3.7
NEKO_ROOT  := $(ROOT)/.toolchain/neko
HL_ROOT    := $(ROOT)/.toolchain/hashlink

export HAXE_STD_PATH  := $(HAXE_ROOT)/std
export NEKOPATH       := $(NEKO_ROOT)
export HAXELIB_PATH   := $(ROOT)/.haxelib
export LD_LIBRARY_PATH := $(NEKO_ROOT):$(HL_ROOT):$(LD_LIBRARY_PATH)
export PATH           := $(HAXE_ROOT):$(NEKO_ROOT):$(HL_ROOT):$(PATH)

.DEFAULT_GOAL := build

.PHONY: bootstrap build build-core build-web \
        test test-interp test-node test-hl e2e lint fmt validate clean loc help

## bootstrap: install the pinned toolchain into .toolchain/ (sudo-free)
bootstrap:
	@bash scripts/bootstrap.sh

## build: compile core (all targets) + web bundle
build: build-core build-web

build-core:
	haxe build/core-node.hxml
	haxe build/core-hl.hxml

## build-web: compile the shipped JS bundle
build-web:
	haxe build/web.hxml

## test: run the core suite on all three proof targets
test: test-interp test-node test-hl

test-interp:
	@echo "== core :: interp =="
	@haxe build/core-interp.hxml

test-node:
	@echo "== core :: node =="
	@haxe build/core-node.hxml && node bin/core-node.js

test-hl:
	@echo "== core :: hashlink =="
	@haxe build/core-hl.hxml && hl bin/core.hl

## e2e: Playwright end-to-end suite (requires `pnpm install` first)
e2e: build-web
	@if [ -d node_modules ]; then pnpm exec playwright test; \
	else echo "skip e2e: run 'pnpm install' first"; fi

## lint: haxe-checkstyle over src/ (skips cleanly if not installed)
lint:
	@if haxelib list 2>/dev/null | grep -q checkstyle; then \
		haxelib run checkstyle -c checkstyle.json -s src || exit 1; \
	else echo "skip lint: haxelib install checkstyle"; fi

## fmt: format src/ + test/ with haxe-formatter (skips cleanly if absent)
fmt:
	@if haxelib list 2>/dev/null | grep -q formatter; then \
		haxelib run formatter -s src -s test; \
	else echo "skip fmt: haxelib install formatter"; fi

## loc: report source LOC against the <=8k target for this change
loc:
	@printf "src LOC: "; find src -name '*.hx' | xargs wc -l 2>/dev/null | tail -1 | awk '{print $$1}'

## validate: the binary-truth gate — build all targets + tests + lint
validate: build test lint loc
	@echo "validate: OK"

clean:
	rm -rf bin/* www/app.js www/app.js.map dump

help:
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/## //'
