# Sandbox organization
- scenes/: test entry scenes
- characters/<character>/: character scenes and scripts
- targets/: reusable test targets
- spells/core/: shared spell logic and data schema
- spells/<spell>/: spell scenes, scripts and editable resources
- animation/: skeletal animation tests
- docs/: instructions
Keep .uid files alongside their scripts. Update resource paths when moving files. Preserve existing settings and validate references before testing.
