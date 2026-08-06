# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Autonomous Agents (aa-26)** - Educational project implementing Reynolds' steering behaviors in Godot 4.6 for CMPU-4031. Currently implements the **Seek** behavior as a foundation for more complex autonomous agent systems.

## Running the Project

```bash
# Launch Godot editor with NVIDIA GPU (default)
godot-dev editor

# Run current scene
godot-dev run

# Use integrated GPU (battery saving)
godot-dev --gpu integrated editor

# Launch project manager
godot-dev launch
```

**Note:** The `godot-dev` script is in `~/bin/godot-dev` and handles GPU selection for hybrid graphics systems.

## Architecture

### Core Components

**Steering Behavior System**
- `boid.gd` (boid:71) - Main autonomous agent implementing seek behavior
  - Physics-based movement with mass, velocity, acceleration
  - `calculate_force()` - Computes steering force (desired velocity - current velocity)
  - `_physics_process()` - Updates velocity, position, and rotation each frame
  - Uses CharacterBody3D for physics integration

**Scene Structure** (`seek.tscn`)
- **Boid** (CharacterBody3D) - The autonomous agent
  - Exports: `target` (Node3D), `speed`, `mass`, `max_speed`
  - BoxMesh visual representation (0.1×0.1×0.5, blue)
  - Auto-rotates to face movement direction via `look_at()`

- **Target** (Marker3D with `target.gd`) - Moving goal
  - Relocates randomly every 3 seconds within 4×4 area
  - Red sphere mesh for visualization
  - Timer-driven random movement

### Debug Visualization

Uses `DebugDraw3D` addon (GDExtension) for real-time vector visualization:
- **Orange arrow** - Desired velocity (where agent wants to go)
- **Blue arrow** - Current velocity (actual movement)
- **Brown arrow** - Forward direction (agent's facing)

Call `DebugDraw3D.draw_arrow(start, end, color, arrow_size)` from any script.

### Physics Configuration

- Engine: **Jolt Physics** (configured in project.godot)
- Rendering: Mobile renderer for performance
- Main scene: `seek.tscn` (uid://duwvmsb0yjsdb)

## Git Workflow

```bash
# Fetch updates from class repo
git fetch upstream

# Merge instructor's changes
git merge upstream/main

# Push to your fork
git push origin main
```

**Remotes:**
- `origin` - Your fork (cadrianmae/aa-26)
- `upstream` - Class repo (skooter500/aa-26)

## Extending Steering Behaviors

To add new behaviors (flee, arrive, wander, etc.):

1. Add behavior calculation method to `boid.gd`
2. Combine forces in `calculate_force()` using weighted sum
3. Add exports for behavior-specific parameters
4. Use DebugDraw3D to visualize new force vectors

Example pattern:
```gdscript
func calculate_flee():
    var away_from_threat = global_position - threat.global_position
    return away_from_threat.normalized() * max_speed - velocity

func calculate_force():
    var seek_force = calculate_seek()
    var flee_force = calculate_flee()
    return (seek_force * seek_weight) + (flee_force * flee_weight)
```

## Addons

- **debug_draw_3d** - Real-time 3D debug visualization (GDExtension)
- **csg_toolkit** - Constructive Solid Geometry tools for level design
