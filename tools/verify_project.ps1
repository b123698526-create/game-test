# Static project checks; run with PowerShell from any working directory.
# Godot runtime testing is a separate acceptance gate.
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$actual = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
$files = [Collections.Generic.List[object]]::new()
$issues = [Collections.Generic.List[string]]::new()
$q = [Collections.Generic.Queue[string]]::new()
$q.Enqueue($root)
while ($q.Count) {
    foreach ($f in Get-ChildItem -LiteralPath $q.Dequeue() -Force) {
        if ($f.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if ($f.PSIsContainer) {
            if ($f.Name -notin @('.git', '.godot')) { $q.Enqueue($f.FullName) }
            continue
        }
        $files.Add($f)
        [void]$actual.Add($f.FullName.Substring($root.Length + 1).Replace('\','/'))
    }
}
$classes = @{}
$uids = @{}
$gd = 0
$resources = 0
$refs = 0
foreach ($f in $files) {
    if ($f.Extension -notin @('.gd','.tscn','.tres','.godot','.import','.uid')) { continue }
    $p = $f.FullName.Substring($root.Length + 1).Replace('\','/')
    $nested = ''
    $dir = $f.Directory
    while ($dir.FullName -ne $root) {
        if (Test-Path -LiteralPath (Join-Path $dir.FullName 'project.godot')) {
            $nested = $dir.FullName.Substring($root.Length + 1).Replace('\','/') + '/'
            break
        }
        $dir = $dir.Parent
    }
    $s = [IO.File]::ReadAllText($f.FullName)
    if ($f.Extension -eq '.gd') {
        $gd++
        foreach ($m in [regex]::Matches($s, '(?m)^class_name\s+(\w+)')) {
            $key = $nested + $m.Groups[1].Value
            if ($classes.ContainsKey($key)) { $issues.Add("Duplicate class: $key ($p)") }
            else { $classes[$key] = $p }
        }
        if ($s -match 'LevelManager\.ChangeTilemapBounds\s*\(') {
            $issues.Add("Obsolete LevelManager API: $p")
        }
    }
    if ($f.Extension -in @('.tscn','.tres','.godot')) { $resources++ }
    if ($f.Extension -eq '.uid') {
        $m = [regex]::Match($s, '^uid://[a-z0-9]+')
    } elseif ($f.Extension -eq '.import') {
        $m = [regex]::Match($s, '(?m)^uid="(uid://[a-z0-9]+)"')
    } else {
        $m = [regex]::Match($s, '(?m)^\[gd_(?:scene|resource)[^\r\n]*?uid="(uid://[a-z0-9]+)"')
    }
    if ($m.Success) {
        $uid = if ($m.Groups.Count -gt 1) { $m.Groups[1].Value } else { $m.Value }
        $key = $nested + $uid
        if ($uids.ContainsKey($key)) { $issues.Add("Duplicate UID: $key ($p)") }
        else { $uids[$key] = $p }
    }
    if ($f.Extension -eq '.uid') { continue }
    foreach ($m in [regex]::Matches($s, '"\*?res://([^"]+)"')) {
        $ref = $m.Groups[1].Value
        if ($ref.StartsWith('.godot/') -or $ref.EndsWith('/')) { continue }
        $refs++
        if (!$actual.Contains($nested + $ref)) { $issues.Add("Missing or case-mismatched resource: $p -> $ref") }
    }
}
# Validate exact Git paths, not Windows' case-insensitive filesystem lookup.
$psi = [Diagnostics.ProcessStartInfo]::new()
$psi.FileName = (Get-Command git -CommandType Application | Select-Object -First 1).Source
$psi.WorkingDirectory = $root
$psi.UseShellExecute = $false
$psi.RedirectStandardOutput = $true
$psi.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
foreach ($arg in @('ls-files','-z')) { [void]$psi.ArgumentList.Add($arg) }
$proc = [Diagnostics.Process]::Start($psi)
$out = $proc.StandardOutput.ReadToEnd()
$proc.WaitForExit()
if ($proc.ExitCode -ne 0) { throw 'git ls-files failed' }
foreach ($p in $out.Split([char]0, [StringSplitOptions]::RemoveEmptyEntries)) {
    if (!$actual.Contains($p)) { $issues.Add("Git path case or missing file: $p") }
}
# Targeted regression sentinels: these check source contracts, not runtime behavior.
$checks = @(
    @('Leves/scripts/level.gd', 'current_tilemap_bounds = camera_bounds', 'camera field'),
    @('Leves/scripts/level.gd', 'if pick_random_map_without_start_map():', 'failed transition guard'),
    @('Player/scripts/Player.gd', 'if not _attack_direction_locked:', 'attack direction lock'),
    @('Player/scripts/Player.gd', 'attack_hit_box.set_deferred("monitorable", enabled)', 'attack monitorable gate'),
    @('Player/scripts/Player.gd', 'PlayerHur.update_hp(hp, _max_hp)', 'HUD sync'),
    @('GUI/player_hud/player_hud.gd', 'for i in hearts.size():', 'HUD bounds'),
    @('Player/scripts/state_attack.gd', 'generation == _entry_generation', 'attack timer generation'),
    @('Player/scripts/state_stun.gd', 'generation == _entry_generation', 'stun timer generation'),
    @('Enemies/script/states/enemy_state_attack.gd', 'generation == _entry_generation', 'enemy timer generation'),
    @('Tile Mape/map.gd', 'LevelManager.get_layer_world_rect(layer)', 'shared bounds'),
    @('Tile Mape/LevelTileMap.gd', 'LevelManager.get_layer_world_rect(layer)', 'legacy shared bounds')
)
foreach ($c in $checks) {
    if (![IO.File]::ReadAllText((Join-Path $root $c[0])).Contains($c[1])) {
        $issues.Add("Regression sentinel missing: $($c[2])")
    }
}
& git -C $root diff HEAD --check
if ($LASTEXITCODE -ne 0) { $issues.Add('Git diff check failed') }
"Files=$($files.Count) Scripts=$gd Resources=$resources References=$refs ClassNames=$($classes.Count) UIDDefinitions=$($uids.Count) Sentinels=$($checks.Count) Issues=$($issues.Count)"
$issues.ToArray()
if ($issues.Count) { exit 1 }
'STATIC CHECKS PASSED; Godot runtime not tested.'
