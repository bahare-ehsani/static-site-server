#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

SOURCE_DIR="${SCRIPT_DIR}/../site/"

REMOTE_USER="${REMOTE_USER:-}"
REMOTE_HOST="${REMOTE_HOST:-}"
REMOTE_DIR="${REMOTE_DIR:-}"

SSH_KEY="$HOME/.ssh/static_site_deploy_key"

validate_config() {
    local var

    for var in REMOTE_HOST REMOTE_USER REMOTE_DIR; do
        if [[ -z "${!var}" ]]; then
            echo "ERROR: Required environment variable '$var' is not set." >&2
            exit 1
        fi
    done
}

check_dependencies() {
    local cmd

    for cmd in rsync ssh find; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "ERROR: Required command '$cmd' is not installed." >&2
            exit 1
        fi
    done
}

validate_paths() {
    if [[ ! -d "$SOURCE_DIR" ]]; then
        echo "ERROR: Source directory does not exist." >&2
	exit 1
    fi

    if [[ ! -r "$SOURCE_DIR" ]] || [[ ! -x "$SOURCE_DIR" ]]; then
	echo "ERROR: Insufficient permissions to access source directory." >&2
	exit 1
    fi

    local unreadable_file

    if ! unreadable_file=$(find "$SOURCE_DIR" -type f ! -readable -print -quit); then
	echo "ERROR: Failed to inspect source files." >&2
        exit 1
    fi

    if [[ -n "$unreadable_file" ]]; then
	echo "ERROR: Source file is not readable: $unreadable_file" >&2
	exit 1
    fi

    if [[ ! -f "$SSH_KEY" ]]; then
        echo "ERROR: SSH private key not found." >&2
        exit 1
    fi

    if [[ ! -r "$SSH_KEY" ]]; then
        echo "ERROR: SSH private key is not readable." >&2
        exit 1
    fi
}

parse_arguments() {
    DRY_RUN=true

    if [[ "$#" -gt 1 ]]; then
        echo "Usage: $0 [--dry-run | --apply]" >&2
        exit 1
    fi

    case "${1:-}" in
        --dry-run)
            DRY_RUN=true
            ;;
        --apply)
            DRY_RUN=false
            ;;
        "")
            ;;
        *)
            echo "Usage: $0 [--dry-run | --apply]" >&2
            exit 1
            ;;
    esac
}

deploy_site() {
    local rsync_args=(
        -avz
        --itemize-changes
        -e "ssh -i $SSH_KEY -o IdentitiesOnly=yes"
    )

    if [[ "$DRY_RUN" == true ]]; then
        rsync_args+=(--dry-run)
        echo "Running in DRY-RUN mode..."
    else
        echo "Starting deployment..."
    fi

    rsync "${rsync_args[@]}" \
        "$SOURCE_DIR" \
        "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_DIR}"
}

main() {
    check_dependencies
    parse_arguments "$@"
    validate_config
    validate_paths
    deploy_site
}

main "$@"
