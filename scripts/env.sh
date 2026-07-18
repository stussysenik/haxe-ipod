# shellcheck shell=bash
# Source this to put the project-local Haxe toolchain on PATH.
#   . scripts/env.sh
# Everything lives under .toolchain/ (git-ignored); `make bootstrap` populates it.

_env_sh_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"

export HAXE_ROOT="$_env_sh_dir/.toolchain/haxe-4.3.7"
export NEKO_ROOT="$_env_sh_dir/.toolchain/neko"
export HL_ROOT="$_env_sh_dir/.toolchain/hashlink"

export HAXE_STD_PATH="$HAXE_ROOT/std"
export NEKOPATH="$NEKO_ROOT"
export HAXELIB_PATH="$_env_sh_dir/.haxelib"

# Neko (for haxelib) and HashLink share libraries via LD_LIBRARY_PATH.
export LD_LIBRARY_PATH="$NEKO_ROOT:$HL_ROOT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PATH="$HAXE_ROOT:$NEKO_ROOT:$HL_ROOT:$PATH"
