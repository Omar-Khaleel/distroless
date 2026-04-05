#!/bin/bash
mkdir -p test_archive/usr/share/doc/mypkg
ln -s /etc/passwd test_archive/usr/share/doc/mypkg/copyright
tar -cf test.tar -C test_archive usr
tmp=$(mktemp -d)
tar -xf test.tar -C "$tmp" "usr/share/doc/mypkg/copyright"
ls -la "$tmp/usr/share/doc/mypkg/copyright"
cat "$tmp/usr/share/doc/mypkg/copyright" | head -n 5
