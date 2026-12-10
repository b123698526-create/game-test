# Unified release design (local candidate)
The source snapshot is the full formal RPG plus its Tests, not the older sandbox.
A version is pinned to a full Git commit. Native source paths are preserved.
Build from git archive in a temporary project; use Web GL Compatibility only in the export copy.
Each entry has a separate export and verified artifact digest. The local Hub has two
views over the same catalog. A failed or missing test is not linked.
The local snapshot includes Boss dependencies and unreviewed assets. Do not push,
publish, or expose these artifacts outside loopback until public scope is approved.
Existing historical branches remain untouched. No semantic release tag is assigned
until release acceptance. The build tool uses all_resources: even Test PCKs may contain
Boss assets. Do not treat Test exports as public-safe.

## Independent entry versions (catalog schema 2)
Each verified entry has a stable id@full-source-commit identity, display_version,
source_commit, and related_versions. Set display labels in hub/version-labels.json
by exact identity; do not rename artifact paths or change fingerprints. New source
snapshots may contain only the newly verified feature; older snapshots remain in
feature history. The release selector uses the RPG label when present, otherwise
the source snapshot identifier. Explicit related_versions may reference another
verified entry by identity. same-source means shared source, not proven integration;
use integrated only after verifying actual integration. Never infer integration from
matching display labels. Unlabelled entries retain their source snapshot identifier.
