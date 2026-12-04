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

## World Data Strategy

World data is stored in fixed geographic chunks.

Chunks are shared between game saves.

Layers:

1. Raw geographic data
2. Generated game world
3. Save game modifications


## World Structure

World data is divided into fixed geographic chunks.

A chunk always represents the same real-world area.

Chunks are cached globally and reused across all game worlds.

Layers:

1. Raw OSM data
2. Processed world data
3. Save game modifications


## World Data Layers

Layer 1
Raw geographic data

- OpenStreetMap
- Elevation data

Layer 2
Generated world data

- Terrain
- Roads
- Buildings

Layer 3
Game state modifications

- Player structures
- Looted containers
- Destroyed objects


# Current Prototype Architecture

World
├── TerrainManager
├── ChunkManager
├── NavigationRegion3D
│   ├── Ground
│   └── Static Obstacles
├── Player
├── CameraRig
│   └── Camera3D
├── WorldEnvironment
└── DirectionalLight3D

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


## TerrainManager

Responsibilities:

- terrain generation
- terrain chunk creation
- elevation data integration (future)
- terrain updates


## ChunkManager

Responsibilities:

- chunk loading
- chunk unloading
- chunk caching
- geographic chunk lookup


## WorldChunk

Represents a fixed geographic region of the world.

Properties:

- chunk coordinates
- geographic boundaries
- terrain state
- OSM state

WorldChunks are shared between all game worlds and can be reused from cache.


## Chunk Coordinate System

Chunks are identified using geographic coordinates.

A chunk always maps to the same real-world area.

Chunk IDs are calculated from:

- latitude
- longitude

This guarantees that the same geographic region always uses the same chunk identifier.

## Camera Modes

The camera system supports multiple modes.

Examples:

- Character mode
- Vehicle mode
- Aircraft mode


## OSM Data Pipeline

World chunk loading follows this process:

Chunk
→ Geographic bounds
→ OSM cache lookup

Cache Hit
→ Load cached OSM data

Cache Miss
→ Download OSM data
→ Store in cache
→ Parse OSM data

Parsed OSM data currently supports:

- Nodes
- Ways
- Relations


## OSM Road Extraction

Road extraction is based on OSM ways containing the
"highway" tag.

Current pipeline:

OSM Data
→ Parse JSON
→ Extract highway ways
→ Classify road types
→ Generate statistics

Supported road classifications include:

- motorway
- trunk
- primary
- secondary
- tertiary
- residential
- service
- track
- path
- footway

## Road Geometry Pipeline

Road geometry is generated from OSM highways.

Pipeline:

OSM Data
→ Parse JSON
→ Build node index
→ Extract highways
→ Resolve node references
→ Generate ordered geographic point lists

Road geometry stores:

- road identifier
- road type
- ordered geographic coordinates



## Road Visualization

Extracted road geometry can be visualized directly inside the game world.

Pipeline:

OSM Data
→ Parse JSON
→ Extract highways
→ Build road geometry
→ Convert geographic coordinates
→ Render road lines

Current implementation uses debug line rendering for development and validation purposes.

## World Coordinate System

Geographic coordinates are converted into local world coordinates relative to a configurable world origin.

Pipeline:

Latitude / Longitude
→ World Origin Offset
→ Local World Position

This allows OSM data to be rendered around a local origin while preserving geographic relationships.


## Editor Buildings

Editor buildings are user-created abstractions based on one or more source OSM buildings.

An EditorBuilding keeps references to all source OSM building IDs while storing editor-specific properties.

Current properties:

- Editor ID
- Source OSM building IDs
- Floor count
- Basement flag

Future properties:

- Walls
- Doors
- Windows
- Lighting
- Furniture
- Stairs
- Elevators
