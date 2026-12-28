#!/usr/bin/env bash
# Top-down render of the puzzle-piece layouts.
# Uses a distant "top-down" camera (eye at z=10, centre at origin), which is
# as close to orthographic as the OpenSCAD CLI camera options allow.
# Each piece keeps its own colour from the .scad (pair: orange H + blue V;
# quad: orange/blue/green/red).
set -e

SCAD="$(dirname "$0")/jixelz_piece.scad"
OUT="$(dirname "$0")"

render() { # $1 = part, $2 = outfile
    openscad --export-format png -o "$2" --imgsize=800,800 \
        --camera=0,0,10,0,0,0 --viewall -D "part=\"$1\"" "$SCAD"
}

render pair "$OUT/pair_top.png"
render quad "$OUT/quad_top.png"
