#!/usr/bin/env bash
# Fetch upstream reference sources into refs/ (git-ignored).
#
# These clones are for READING only (porting notes, patches, defconfigs).
# Nothing in the build uses them. Every clone has depth 1 at a fixed ref, so
# re-running the script updates each clone to that ref and prints the commit
# it ended up at. Branches are re-fetched each run; a tag or commit that is
# already checked out is skipped without network access.
#
# Usage: scripts/fetch-refs.sh [name ...]   (default: all)
# Env:   REFS_DIR  where to put clones (default: <repo>/refs)
#
# Where each URL and ref comes from is recorded in docs/SOURCES.md.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REFS_DIR="${REFS_DIR:-${REPO_ROOT}/refs}"

# name | url | kind (branch, tag or commit) | ref
REFS=(
    # OpenWrt, tip of master.
    "openwrt|https://github.com/openwrt/openwrt.git|branch|master"
    # Linux longterm 6.18. Matches OpenWrt target/linux/mediatek (KERNEL_PATCHVER 6.18,
    # LINUX_VERSION-6.18 = .66), so OpenWrt's patches can be compared one-to-one.
    "linux|https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git|tag|v6.18.66"
    # Trusted Firmware-A upstream, latest release.
    "trusted-firmware-a|https://git.trustedfirmware.org/TF-A/trusted-firmware-a.git|tag|v2.16.0"
    # MediaTek TF-A fork used by OpenWrt: PKG_SOURCE_URL / PKG_SOURCE_VERSION in
    # package/boot/arm-trusted-firmware-mediatek/Makefile (tip of branch "mtksoc").
    "arm-trusted-firmware-mtk|https://github.com/mtk-openwrt/arm-trusted-firmware.git|commit|476cf6629f7675c9857b59458851dda64de88343"
    # U-Boot upstream (source.denx.de redirects here). OpenWrt uses the release
    # tarball of this version (package/boot/uboot-mediatek PKG_VERSION) plus its own
    # patches, not a git fork.
    "u-boot|https://git.u-boot-project.org/u-boot/u-boot.git|tag|v2026.07"
    # Candidate layers. Checked for reference only, not used in the build.
    "meta-linux-mainline|https://github.com/unnecessary-abstraction/meta-linux-mainline.git|branch|master"
    "meta-arm|https://git.yoctoproject.org/meta-arm|branch|wrynose"
)

log() { printf '[fetch-refs] %s\n' "$*" >&2; }

# fetch_ref <name> <url> <kind> <ref>
fetch_ref() {
    local name="$1" url="$2" kind="$3" ref="$4"
    local dir="${REFS_DIR}/${name}"
    local head refspec target

    if [[ ! -d "${dir}/.git" ]]; then
        log "${name}: new clone of ${url} @ ${ref}"
        git init -q "${dir}"
        git -C "${dir}" remote add origin "${url}"
    elif [[ "$(git -C "${dir}" remote get-url origin)" != "${url}" ]]; then
        log "${name}: remote URL changed, now ${url}"
        git -C "${dir}" remote set-url origin "${url}"
    fi
    head="$(git -C "${dir}" rev-parse -q --verify HEAD 2>/dev/null || true)"

    case "${kind}" in
        commit)
            target="${ref}"
            refspec="${ref}"
            ;;
        tag)
            # Tags do not move: once fetched, the local copy is enough.
            target="$(git -C "${dir}" rev-parse -q --verify "refs/tags/${ref}^{commit}" 2>/dev/null || true)"
            refspec="+refs/tags/${ref}:refs/tags/${ref}"
            ;;
        branch)
            target=""  # always ask the remote for the current tip
            refspec="+refs/heads/${ref}:refs/remotes/origin/${ref}"
            ;;
        *)
            log "${name}: unknown ref kind '${kind}'"
            return 1
            ;;
    esac

    if [[ -n "${head}" && "${head}" == "${target}" ]]; then
        log "${name}: already at ${ref}, skipping"
    else
        log "${name}: fetching ${kind} ${ref}"
        git -C "${dir}" fetch -q --depth 1 --no-tags origin "${refspec}"
        target="$(git -C "${dir}" rev-parse 'FETCH_HEAD^{commit}')"
        if [[ "${head}" == "${target}" ]]; then
            log "${name}: already up to date"
        else
            git -C "${dir}" checkout -q --detach "${target}"
            # Drop objects the move left unreachable, so clones stay small.
            git -C "${dir}" reflog expire --expire=now --all
            git -C "${dir}" gc -q --prune=now
        fi
    fi

    printf '%-26s %-10s %s  %s\n' "${name}" "${ref:0:10}" \
        "$(git -C "${dir}" rev-parse HEAD)" \
        "$(git -C "${dir}" log -1 --format=%cs)"
}

main() {
    mkdir -p "${REFS_DIR}"
    local want=("$@") entry name url kind ref line found=0 failed=()
    local results=()

    for entry in "${REFS[@]}"; do
        IFS='|' read -r name url kind ref <<<"${entry}"
        if ((${#want[@]})) && [[ ! " ${want[*]} " == *" ${name} "* ]]; then
            continue
        fi
        found=1
        if line="$(fetch_ref "${name}" "${url}" "${kind}" "${ref}")"; then
            results+=("${line}")
        else
            failed+=("${name}")
        fi
    done

    if ((!found)); then
        log "no reference named: ${want[*]}"
        exit 2
    fi

    printf '\n%-26s %-10s %-40s  %s\n' NAME REF COMMIT DATE
    printf '%s\n' "${results[@]}"

    if ((${#failed[@]})); then
        log "FAILED: ${failed[*]}"
        exit 1
    fi
}

main "$@"
