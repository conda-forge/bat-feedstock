@echo on

set CARGO_PROFILE_RELEASE_STRIP=symbols
set CARGO_PROFILE_RELEASE_LTO=fat

set CARGO_EXTRA_ARGS=
if %target_platform% neq %build_platform% (
  if %target_platform%==win-arm64 (
    set CARGO_EXTRA_ARGS=--target aarch64-pc-windows-msvc
  )
)

cargo install --no-track --locked --root "%PREFIX%" --path . %CARGO_EXTRA_ARGS% || exit 1

cargo-bundle-licenses ^
    --format yaml ^
    --output "%SRC_DIR%\THIRDPARTY.yml" ^
    || exit 1
