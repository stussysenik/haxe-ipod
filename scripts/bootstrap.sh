#!/usr/bin/env bash
# Reproducible, sudo-free toolchain bootstrap for haxe-ipod.
# Installs pinned Haxe + Neko + HashLink into .toolchain/ and utest into .haxelib/.
# Idempotent: skips any component already present.
set -euo pipefail

HAXE_VERSION=4.3.7
NEKO_VERSION=2.4.1
NEKO_TAG=v2-4-1
HL_VERSION=1.14
UTEST_VERSION=1.13.2
FORMATTER_VERSION=1.18.0
CHECKSTYLE_VERSION=2.9.0

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TC="$ROOT/.toolchain"
mkdir -p "$TC"

need() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' is required but not found on PATH." >&2; exit 1; }; }
need curl; need tar; need make; need cc

# --- Haxe ---------------------------------------------------------------
if [ ! -x "$TC/haxe-$HAXE_VERSION/haxe" ]; then
  echo ">> Installing Haxe $HAXE_VERSION"
  curl -sSL -o "$TC/haxe.tar.gz" \
    "https://github.com/HaxeFoundation/haxe/releases/download/$HAXE_VERSION/haxe-$HAXE_VERSION-linux64.tar.gz"
  tar xzf "$TC/haxe.tar.gz" -C "$TC"
  rm -f "$TC/haxe.tar.gz"
  # Release tarball extracts to a build-hash dir; normalise the name.
  mv "$TC"/haxe_*/ "$TC/haxe-$HAXE_VERSION" 2>/dev/null || mv "$TC"/haxe-"$HAXE_VERSION"-* "$TC/haxe-$HAXE_VERSION" 2>/dev/null || true
else
  echo ">> Haxe $HAXE_VERSION present"
fi

# --- Neko (runtime for haxelib) -----------------------------------------
if [ ! -f "$TC/neko/libneko.so.2" ]; then
  echo ">> Installing Neko $NEKO_VERSION"
  curl -sSL -o "$TC/neko.tar.gz" \
    "https://github.com/HaxeFoundation/neko/releases/download/$NEKO_TAG/neko-$NEKO_VERSION-linux64.tar.gz"
  tar xzf "$TC/neko.tar.gz" -C "$TC"
  rm -f "$TC/neko.tar.gz"
  rm -rf "$TC/neko"
  mv "$TC"/neko-*-linux64 "$TC/neko"
else
  echo ">> Neko $NEKO_VERSION present"
fi

# --- HashLink (built from source; no prebuilt Linux binary exists) -------
if [ ! -x "$TC/hashlink/hl" ]; then
  echo ">> Building HashLink $HL_VERSION from source"
  curl -sSL -o "$TC/hl.tar.gz" \
    "https://github.com/HaxeFoundation/hashlink/archive/refs/tags/$HL_VERSION.tar.gz"
  tar xzf "$TC/hl.tar.gz" -C "$TC"
  rm -f "$TC/hl.tar.gz"
  # Only the VM + libhl are needed for headless core tests (std + pcre2 are baked in).
  make -C "$TC/hashlink-$HL_VERSION" libhl hl -j"$(nproc)"
  mkdir -p "$TC/hashlink"
  cp "$TC/hashlink-$HL_VERSION/hl" "$TC/hashlink-$HL_VERSION/libhl.so" "$TC/hashlink/"
  rm -rf "$TC/hashlink-$HL_VERSION"
else
  echo ">> HashLink $HL_VERSION present"
fi

# --- Project-local haxelib + utest --------------------------------------
# shellcheck source=/dev/null
. "$ROOT/scripts/env.sh"
mkdir -p "$ROOT/.haxelib"
haxelib setup "$ROOT/.haxelib" >/dev/null
install_lib() { # name version
  if ! haxelib list 2>/dev/null | grep -q "$1:.*\[$2\]"; then
    echo ">> Installing $1 $2"
    haxelib install "$1" "$2" --always >/dev/null 2>&1
    haxelib set "$1" "$2" >/dev/null 2>&1 || true
  else
    echo ">> $1 $2 present"
  fi
}
install_lib utest "$UTEST_VERSION"
install_lib formatter "$FORMATTER_VERSION"
install_lib checkstyle "$CHECKSTYLE_VERSION"

echo "OK: toolchain ready."
echo "   Haxe     $("$TC/haxe-$HAXE_VERSION/haxe" --version 2>/dev/null)"
echo "   HashLink $HL_VERSION, Neko $NEKO_VERSION, utest $UTEST_VERSION"
