#!/bin/sh
# Fixture: uname on Darwin/arm64.
case $1 in
  -s) printf 'Darwin\n' ;;
  -m) printf 'arm64\n' ;;
  *) printf 'unknown\n' ;;
esac
