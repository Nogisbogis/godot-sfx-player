# Godot SFX Player

Play sound effects by file name in Godot 4. Put your sounds in a folder, then call:

```gdscript
SFX.play("doors_chest_open_iron_v01")
```

No `AudioStreamPlayer` nodes to place, no `preload` lines, no list of sounds to maintain. The repository comes with 60 free sound effects, so you can hear something right away.

![Demo sound board](docs/demo.png)

## Why

In a small project, every new sound usually means one more node and one more export variable. Sounds also cut each other off when they share a player. This addon scans a folder, keeps a pool of players, and plays whatever you name.

## Install

1. Copy `addons/friedspin_sfx/` into your project.
2. Put your `.ogg` or `.wav` files into `res://sfx/`. Subfolders are fine. To try it, copy the `sfx/` folder from this repository.
3. Turn on **SFX Player** under *Project > Project Settings > Plugins*. That adds the autoload `SFX`.

To try the demo, open this repository as a project in Godot and press play.

## Use

```gdscript
SFX.play("combat_punch_kick_v01")              # by file name, without extension
SFX.play("combat_punch_kick_v01", -6.0, 0.05)  # quieter, with up to 5 % pitch variation
SFX.play_random("footsteps_")                  # any sound whose name starts like this
```

| Method | What it does |
|---|---|
| `play(name, volume_db = 0.0, pitch_jitter = -1.0)` | Plays a sound and returns its `AudioStreamPlayer`, or `null` with a warning if the name is unknown |
| `play_random(prefix, volume_db = 0.0, pitch_jitter = -1.0)` | Plays a random match, never the same one twice in a row if there is a choice |
| `list(prefix = "")` | All matching names, sorted |
| `has_sound(name)` | Whether the scan found this name |
| `set_root(path)` | Scans another folder |
| `rescan()` | Scans again after files were added |
| `stop_all()` | Stops everything |

Settings at the top of `sfx_player.gd`: `sfx_root`, `pool_size` (16 sounds at once, after that the oldest slot is reused), `bus`, `default_pitch_jitter`, `prefer_ogg`.

## Good to know

- File names have to be unique across subfolders. If two files share a name, one of them wins.
- The player is not positional. For sounds in 2D or 3D space use `AudioStreamPlayer2D` or `AudioStreamPlayer3D`.
- For loops, turn on *Loop* in the Import dock.
- Tested with Godot 4.7.2. It should work from 4.2 on, but I have not tested older versions.

## Tests

```
godot --headless --path . --import
godot --headless --path . res://tests/run.tscn
```

## License

Code: [MIT](LICENSE). Sounds in `sfx/`: [CC BY 4.0](sfx/LICENSE.txt), credit "Sound effects: FriedSpin".

The sounds are part of a larger paid collection on [itch.io](https://friedspin.itch.io/friedspin-sfx-complete). The addon works with any sounds and does not need it.

Demo, tests and this text were written with the help of Claude Code.

Bug reports and pull requests are welcome.
