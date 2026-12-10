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
