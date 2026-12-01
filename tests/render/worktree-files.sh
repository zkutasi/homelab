# shellcheck shell=bash
# Sourced by the render tests. Run from the repository root.

# Prints the repository's files that match the given pathspecs as they are in the working tree, NUL-separated:
# tracked files that still exist (a deleted file that isn't staged yet is left out) plus untracked files that
# aren't ignored (so the ignored private files stay out). Symlinks are listed as they are, without following them.
function worktree_files() {
  local FILE
  while IFS= read -r -d '' FILE; do
    if [ -e "${FILE}" ] || [ -L "${FILE}" ]; then
      printf '%s\0' "${FILE}"
    fi
  done < <(git ls-files -z --cached --others --exclude-standard --deduplicate -- "$@")
}
