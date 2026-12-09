set shell := ["bash", "-c"]

# Help: List available recipes
@help:
    just --list --unsorted

#-------------------------------------------------------------------------------
# Packages
#-------------------------------------------------------------------------------

# Build a package against a nixpkgs channel (default: flake pin).
# E.g. `just build kea nixos-26.11` for the stable leg frablab consumes.
[no-exit-message]
build pkg channel="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -z "{{ channel }}" ]; then
        nix build ".#packages.x86_64-linux.{{ pkg }}" --print-build-logs
    else
        nix build --override-input nixpkgs "github:NixOS/nixpkgs/{{ channel }}" \
            ".#packages.x86_64-linux.{{ pkg }}" --print-build-logs
    fi

# Build a package against all CI channels (reads matrix from _nix-build.yml)
[no-exit-message]
build-matrix pkg:
    #!/usr/bin/env bash
    set -euo pipefail
    mapfile -t channels < <(
        sed -nE 's|^[[:space:]]*-[[:space:]]*github:NixOS/nixpkgs/([^[:space:]#]+).*|\1|p' \
            "{{ justfile_directory() }}/.github/workflows/_nix-build.yml"
    )
    if [ "${#channels[@]}" -eq 0 ]; then
        echo "No nixpkgs channels found in .github/workflows/_nix-build.yml" >&2
        exit 1
    fi
    for channel in "${channels[@]}"; do
        echo "=== $channel ==="
        nix build --override-input nixpkgs "github:NixOS/nixpkgs/$channel" \
            ".#packages.x86_64-linux.{{ pkg }}" --print-build-logs
    done

#-------------------------------------------------------------------------------
# Updates
#-------------------------------------------------------------------------------

# Update a package (version + hash) via its passthru.updateScript, like CI does.
# E.g. `just update kea`
[no-exit-message]
update pkg:
    #!/usr/bin/env bash
    set -euo pipefail
    nix run .#nix-update -- --flake -u "{{ pkg }}"
    rm -f update-git-commits.txt
