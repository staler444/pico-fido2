#!/bin/bash
set -e

VERSION_MAJOR="6"
VERSION_MINOR="6"
NO_EDDSA=0
SUFFIX="${VERSION_MAJOR}.${VERSION_MINOR}"

SECURE_BOOT_PKEY=""

while [[ "$#" -gt 0 ]]; do
    case $1 in
        -k|--key) 
            SECURE_BOOT_PKEY="$2"
            shift 2 # move past the flag and the value
            ;;
        -h|--help)
            echo "Usage: ./build_pico_fido2.sh -k <path_to_pem_file>"
            exit 0
            ;;
        *) 
            echo "Unknown parameter passed: $1"
            exit 1 
            ;;
    esac
done

if [[ -z "${SECURE_BOOT_PKEY}" ]]; then
    echo "Error: Secure Boot key is strictly required."
    echo "Usage: ./build_pico_fido2.sh -k <path_to_pem_file>"
    exit 1
fi

mkdir -p build_release
mkdir -p release

export PICO_SDK_PATH="${PICO_SDK_PATH:-../../pico-sdk}"

cd build_release || exit

rm -rf -- ./*

cmake .. \
    -DPICO_PLATFORM=rp2350 \
    -DPICO_BOARD=pico2 \
    -DSECURE_BOOT_PKEY="${SECURE_BOOT_PKEY}" \
    -DENABLE_EDDSA=1

make -j$(nproc)

mv pico_fido2.uf2 ../release/pico_fido2_rp2350-${SUFFIX}.uf2

echo "Done! Grab your .uf2 file from the release/ directory."
