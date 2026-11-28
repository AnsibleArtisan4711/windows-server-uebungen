#!/usr/bin/env bash
# Gemeinsame Hilfen der Übungsreihe Windows Server Hybrid Administrator (Linux-Modelle). Nur im Testlabor ausführen.
# Alle Dateien liegen unter /tmp/ws04 und werden am Ende gelöscht.
# Hinweis: Es läuft KEIN Windows, KEIN Active Directory, KEIN Azure und KEIN PowerShell. Die Skripte rechnen mit Python 3 an erfundenen Daten;
# Windows- und Azure-Befehle stehen nur in den Aufgaben als Fachwissen und sind nicht ausgeführt.
W=/tmp/ws04
step() { echo; echo "## $*"; }
cmd() { echo "\$ $*"; "$@" 2>&1; return $?; }
run() { echo "\$ $1"; bash -c "$1" 2>&1; return $?; }
lab_down() { rm -rf "$W"; }
lab_up() { lab_down >/dev/null 2>&1; mkdir -p "$W"; chmod 777 "$W"; cd "$W" || exit 1; }
trap 'lab_down >/dev/null 2>&1' EXIT
