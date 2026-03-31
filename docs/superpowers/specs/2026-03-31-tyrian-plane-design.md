# Tyrian-like Shooter - Moving Plane Prototype

## Project Overview
- **Engine**: Godot 4.6
- **Type**: Vertical scrolling shooter (Tyrian-like)
- **Initial Goal**: Executable moving plane with shooting

## Core Mechanics

### Player Plane
- **Movement**: WASD / Arrow keys control
- **Movement Area**: Confined to screen with reserved bottom UI space
- **Shooting**: Hold Space or Z key to fire

### Technical Implementation
- Use `CharacterBody2D` for player plane
- Input via `_input()` or `_physics_process()`
- Projectile system for bullets

## Scope
1. Player can move within bounded screen area
2. Player can shoot projectiles
3. Basic visual feedback (plane sprite, bullet sprites)
4. Project runs without errors
