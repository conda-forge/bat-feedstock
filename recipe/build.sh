#!/usr/bin/env bash

set -o xtrace -o nounset -o pipefail -o errexit

export CARGO_PROFILE_RELEASE_STRIP=symbols
export CARGO_PROFILE_RELEASE_LTO=fat

# Recent rustc versions link linux-gnu targets with the bundled rust-lld by
# default. On ppc64le, gcc emits inline-PLT relocations (R_PPC64_PLTSEQ /
# R_PPC64_PLTCALL) for the -fno-plt in conda-forge's CFLAGS, which rust-lld
# cannot handle. Fall back to the binutils linker there.
# Same workaround as conda-forge/maturin-feedstock and conda-forge/ruff-feedstock.
if [[ "${target_platform}" == linux-ppc64le ]]; then
    export CARGO_BUILD_RUSTFLAGS="${CARGO_BUILD_RUSTFLAGS:-} -C link-arg=-fuse-ld=bfd"
fi

# build statically linked binary with Rust
cargo install --no-track --locked --root "$PREFIX" --path .

cargo-bundle-licenses \
    --format yaml \
    --output THIRDPARTY.yml
