#!/bin/sh
cd "$(dirname "$0")"
exec haxe -cp tasks --run Board
