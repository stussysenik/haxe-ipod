# haxe-ipod — build, test, and validation entry points.
# The toolchain is project-local (.toolchain/, populated by `make bootstrap`).
# scripts/bootstrap.sh fetches linux64 tarballs only, so on any other host
# .toolchain/ stays absent and the gates run against whatever is on PATH.
# Exporting these paths unconditionally poisons NEKOPATH and breaks haxelib
# on such a host, so the block is guarded on .toolchain/ existing.

ROOT       := $(shell pwd)
HAXE_ROOT  := $(ROOT)/.toolchain/haxe-4.3.7
NEKO_ROOT  := $(ROOT)/.toolchain/neko
HL_ROOT    := $(ROOT)/.toolchain/hashlink

ifneq ($(wildcard $(HAXE_ROOT)/haxe),)
export HAXE_STD_PATH  := $(HAXE_ROOT)/std
export NEKOPATH       := $(NEKO_ROOT)
export HAXELIB_PATH   := $(ROOT)/.haxelib
export LD_LIBRARY_PATH := $(NEKO_ROOT):$(HL_ROOT):$(LD_LIBRARY_PATH)
export PATH           := $(HAXE_ROOT):$(NEKO_ROOT):$(HL_ROOT):$(PATH)
endif

# HashLink backend selection. The HL JIT VM (`hl`) has no arm64 build
# (HaxeFoundation/hashlink#557), so on Apple Silicon target 3 of 3 runs as
# HL/C: generate C, compile it against libhl, run the native binary.
HL_PREFIX := $(shell brew --prefix hashlink 2>/dev/null)

.DEFAULT_GOAL := build

.PHONY: bootstrap build build-core build-web \
        test test-interp test-node test-hl e2e lint fmt validate clean loc board help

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
	@if command -v hl >/dev/null 2>&1; then \
		haxe build/core-hl.hxml && hl bin/core.hl; \
	elif [ -n "$(HL_PREFIX)" ]; then \
		echo "   (no hl VM on this host — running HL/C native)"; \
		haxe build/core-common.hxml -hl bin/hlc/core.c && \
		cc -O1 -o bin/core-hlc bin/hlc/*.c -I bin/hlc \
			-I "$(HL_PREFIX)/include" -L "$(HL_PREFIX)/lib" -lhl && \
		./bin/core-hlc; \
	else \
		echo "FAIL: no hl VM and no hashlink C runtime — target 3 of 3 cannot run"; exit 1; \
	fi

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

## board: print the derived board (wave, parity, substrate, sittings)
board:
	@./status.sh

clean:
	rm -rf bin/* www/app.js www/app.js.map dump

help:
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/## //'
