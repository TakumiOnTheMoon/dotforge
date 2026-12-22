#!/bin/sh
# Fixture: uname on Linux/x86_64.
case $1 in
  -s) printf 'Linux\n' ;;
  -m) printf 'x86_64\n' ;;
  *) printf 'unknown\n' ;;
esac
