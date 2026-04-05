#!/bin/bash
while [[ "$#" -gt 0 ]]; do
  case $1 in
    --copyright=*) copyright="${1#*=}" ;;
  esac
  shift
done
echo "COPYRIGHT FILE: $copyright"
cat "$copyright"
