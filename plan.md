Candidate 1
File: private/pkg/debian_spdx.bzl
Function: SPDX_CMD
Vulnerability class: arbitrary file read / symlink escape
Attacker-controlled source: Debian package data archive (`data.tar`, `data.tar.xz`, etc.)
Flow:
1. `debian_spdx.bzl` is a bazel rule that invokes a shell script `SPDX_CMD`.
2. The script un-tars a debian package control file and data file.
3. `tar -xf "$2" -C "$tmp" "usr/share/doc/$3/copyright" >/dev/null 2>&1` extracts the `copyright` file.
4. If the extracted `copyright` is a symlink to an arbitrary path (e.g. `/etc/passwd`), `tar` creates the symlink at `$tmp/usr/share/doc/$3/copyright`.
5. The script assigns `COPYRIGHT="$tmp/usr/share/doc/$3/copyright"`.
6. Then it passes `--copyright=$COPYRIGHT` to the golang program `debian_spdx` via `{generator}`.
7. The `debian_spdx` golang program executes:
```go
if copyright != "" {
    copyrightBytes, err := os.ReadFile(copyright)
    // ...
    copyrightText = string(copyrightBytes)
}
// ...
deb := &v2_3.Package{ ... PackageCopyrightText: copyrightText, ... }
```
8. The file contents (which are from the target of the symlink, e.g. `/etc/passwd`) are bundled into the resulting SPDX JSON metadata file `outputFile`.
9. The SPDX JSON is published as an artifact alongside the distroless image during the build/release process.
Sensitive sink: `os.ReadFile(copyright)` followed by writing its contents into the published SPDX SBOM output.
Boundary broken: An attacker who compromises a package registry (or provides a malicious `.deb` file) can craft a `.deb` where the `copyright` file is a symlink pointing anywhere on the build system's file system (e.g. `/etc/passwd`, GCP credentials, etc.). The build system extracts the symlink and reads the *target* file, publishing its contents in the release artifacts (SBOM).
Why this is a real security bug: This allows arbitrary file read on the build machine to be exposed publicly in the SPDX file. The build consumes untrusted package data (from Debian mirrors or arbitrary `.deb` dependencies) and trusts it implicitly when reading a generated file path.
Realistic impact: Arbitrary file read leading to potential secrets exposure in the published image metadata.
Required conditions:
- Attacker needs to supply a `.deb` package to the build. This happens if distroless builds from a snapshot with a malicious package, or if a user of distroless uses the distroless bazel rules with a malicious `.deb` package.
Why a strict reviewer may reject it:
- The impact relies on building a malicious `.deb`. Since Distroless strictly pins to `snapshot.debian.org`, poisoning upstream Debian is hard, though this applies to any user using the rules.
What evidence is missing: N/A, proof of concept works.
Minimal code snippet:
```bash
if  tar -xf "$2" -C "$tmp" "usr/share/doc/$3/copyright" >/dev/null 2>&1; then
    COPYRIGHT="$tmp/usr/share/doc/$3/copyright"
fi
```
Confidence: strong
Final verdict: reportable
Payout likelihood: medium

I couldn't find other bugs that meet the criteria. The target code base relies on standard bazel functions for most logic.
