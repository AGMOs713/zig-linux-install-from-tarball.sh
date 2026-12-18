#!/bin/sh

# Author: AGMOs713 (agimota) <https://github.com/AGMOs713>
# Created: 18-12-2026
#
# This is free and unencumbered software released into the public domain.
#
# Anyone is free to copy, modify, publish, use, compile, sell, or
# distribute this software, either in source code form or as a
# compiled binary, for any purpose, commercial or non-commercial,
# and by any means.
#
# In jurisdictions that recognize copyright laws, the author or
# authors of this software dedicate any and all copyright interest
# in the software to the public domain.
#
# If the above dedication is not recognized or enforceable in your
# jurisdiction, this software is alternatively licensed under the
# MIT No Attribution License (MIT-0).
#
# SPDX-License-Identifier: Unlicense OR MIT-0

case "$1" in
    help|-h|-help|--help)
    echo "Usage:"
    echo "  $0 [ help | -h | -help | --help ]   print this message"
    echo "  [sudo] $0 <TARBALL>                 install zig from TARBALL"
    exit 0
    ;;

    "")
        echo "Expected one argument."
        echo "Usage:"
        echo "  $0 [ help | -h | -help | --help ]   print this message"
        echo "  [sudo] $0 <TARBALL>                 install zig from TARBALL"
        exit 1
        ;;
    *)
        ;;
esac

PREFIX=/usr
echo "Using $PREFIX as installation prefix."

echo "Checking dependencies..."
if command -v tar >/dev/null 2>&1; then
    :
else
    echo "$0: tar command not found in PATH."
    exit 1
fi

echo "Dependencies satisfied."

echo "Checking existence of '$1'..."
if [ -f "$1" ]; then
    echo "'$1' exists. Extraction may proceed."
else
    echo "'$1' not found. Make sure to specify the right file."
    exit 1
fi

echo "Extracting the name of tar destination directory..."
EXTDIR=$(tar tf "$1" | head -n 1 | cut -d/ -f1)
echo "Name of destination directory: $EXTDIR"

echo "Extracting $1..."
tar xf "$1" -C ./

if [ "$?" -ne 0 ]; then
    echo "$0: extraction failed. Make sure '$1' is the desired zig tarball."
    exit 1
fi

echo "Extraction succeeded to directory '$EXTDIR'."

echo "Changing directory into $EXTDIR..."
cd "$EXTDIR"

missing=2
echo "Checking for expected files and directories..."
if [ -x ./zig ]; then
    missing=$((missing - 1))
fi

if [ -d lib ]; then
    missing=$((missing - 1))
fi

if [ $missing -ne 0 ]; then
    echo "$0: one or more files or directories are missing inside the \
extracted archive directory. Missing: $missing"
    exit $missing
fi

echo "All files and directories found. Proceeding..."

set -e

echo "Creating '$PREFIX/bin' directory (if it doesn't already exist)"
mkdir -p "$PREFIX/bin"

echo "Extracting zig version..."
zig_ver="$(./zig version)"
echo "Found zig version $zig_ver"

echo "Creating '$PREFIX/lib/zig/$zig_ver/' (if it doesn't already exist)"
mkdir -p "$PREFIX/lib/zig/$zig_ver"

echo "Copying 'lib' directory to '$PREFIX/lib/zig/$zig_ver/'..."
cp -rf ./lib "$PREFIX/lib/zig/$zig_ver/"

echo "Copying 'zig' binary to '$PREFIX/lib/zig/$zig_ver/'..."
cp -f ./zig "$PREFIX/lib/zig/$zig_ver/"

echo "Deleting '$PREFIX/bin/zig.old' (if it exists)"
if [ -f "$PREFIX/bin/zig.old" ]; then
    rm -f "$PREFIX/bin/zig.old"
fi

echo "Renaming '$PREFIX/bin/zig' to '$PREFIX/bin/zig.old' (if it exists)"
if [ -f "$PREFIX/bin/zig" ]; then
    mv "$PREFIX/bin/zig" "$PREFIX/bin/zig.old"
fi

echo "Creating symlink to zig binary from '$PREFIX/bin/zig'..."
ln -s "$PREFIX/lib/zig/$zig_ver/zig" "$PREFIX/bin/zig"

set +e

echo "Testing install..."
zig version

if [ "$?" -ne 0 ]; then
    echo "Running 'zig version' failed."
    exit 1
fi

echo "Installation successful!"

echo "Not running cleanup for debug reasons."

exit
