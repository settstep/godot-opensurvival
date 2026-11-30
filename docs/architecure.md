# Architecture

## Vision

Open-world survival RPG.

## Technology

- Godot 4.x
- GDScript
- Git

## Core principles

- Server authoritative
- Singleplayer = Local server
- Multiplayer = Remote server
- Text localization from day one
- Scenario driven gameplay

## Scenario System

Game worlds are created using a scenario.

Examples:

- Pandemic
- Zombie Outbreak
- Nuclear War
- AI Uprising
- Demon Invasion
- Alien Invasion

Scenarios can be extended without changing game code.

## Versioning

The project follows Semantic Versioning.

Format:

MAJOR.MINOR.PATCH

Example:

0.1.0


# Current Prototype Architecture

World
├── Ground
├── Player
└── CameraRig
    └── Camera3D

## Player

Based on CharacterBody3D.

Responsibilities:
- movement
- target position handling
- rotation towards movement direction

## CameraRig

Responsibilities:
- follow target entity
- maintain camera offset

## Input

Current input system:

Left Mouse Button
→ Raycast
→ World Position
→ Player Target Position


## Navigation

The player uses Godot's NavigationAgent3D for pathfinding.

Current setup:

World
├── NavigationRegion3D
│   ├── Ground
│   └── Static Obstacles
├── Player
└── CameraRig

Responsibilities:

- NavigationRegion3D defines walkable areas
- NavigationMesh stores baked navigation polygons
- NavigationAgent3D calculates movement paths
- CharacterBody3D performs physical movement