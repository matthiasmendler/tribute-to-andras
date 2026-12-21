#!/usr/bin/env fish
set -l project (realpath (dirname (status filename))/..)
python3 "$project/build.py"; or exit 1
exec flatpak run org.zdoom.UZDoom -iwad doom2.wad \
    -file "$project/dist/Tribute-to-Andras.pk3" \
    +gl_precache 1 +gl_lights 1 +map TESTMAP +buddha $argv
