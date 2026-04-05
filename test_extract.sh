#!/bin/bash
cat << 'BUILD' > BUILD.test_extract
load("//private/util:extract.bzl", "tar_extract_file")

tar_extract_file(
    name = "test_extract",
    archive = "malicious.tar",
    file = "usr/share/doc/mypkg/copyright",
)
BUILD
