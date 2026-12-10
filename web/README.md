# Version-scoped Web input
The Godot PCK/WASM and source commit remain immutable. Each release has its own
web/shared and web/profiles assets. The renderer derives the HTML shell from the
verified original export and records both shell hashes plus the adapter hashes.
Mage uses the existing gameTouch bridge; RPG and Warrior use existing canvas
keyboard events; skeleton uses Digit1/2/3. The spell reset uses gameTouch.reset.
Desktop controls are hidden by default and can be enabled with the touch toggle.
Touch aim remains separate from movement and casting. No engine re-export is
required for this shell change. Physical-device acceptance remains separate.
Do not publish unreviewed game assets.

Unified build_release and finalize_release now retain the unmodified engine
shell; render_release_hub applies the external adapter. Historical inline
exports are accepted as input and stripped by web_shell.adapt.
To change a published historical adapter, use an explicit reviewed migration;
normal rendering refuses to overwrite different version-scoped adapter assets.

RPG and Mage use a circular joystick. Mage receives analog axes via gameTouch; RPG maps the stick to existing WASD actions with deadzone and hysteresis, preserving the game payload. Spell retains directional buttons; skeleton retains animation buttons. The current local release is an explicitly approved adapter migration, not a new game version.
