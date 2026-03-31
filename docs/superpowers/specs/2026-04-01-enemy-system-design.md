# Enemy System Specification

## Overview
Add enemy ships that spawn from the right side of the screen and move left, with random shooting behavior.

## Requirements

### Enemy Ship
- **Appearance**: Different color from player (e.g., red)
- **Spawn**: From right side of screen at random Y position
- **Movement**: Move left at constant speed
- **Despawn**: When exiting left side of screen
- **Collision**: Player bullets destroy enemy, enemy damages player

### Spawning System
- **Spawn Location**: Right side, outside screen boundary
- **Spawn Y Position**: Random within play area (with margin)
- **Spawn Interval**: Every 2-3 seconds
- **Initial Delay**: 1 second before first spawn

### Enemy Shooting
- **Target**: Player position
- **Frequency**: Random interval (1-3 seconds)
- **Bullet Speed**: Slower than player bullets
- **Damage**: 1 hit point

### Player
- **Health**: 3 hit points
- **Collision with enemy**: Takes damage, brief invulnerability
- **Collision with enemy bullet**: Takes damage, brief invulnerability

### Game State
- **Enemy destroyed**: +10 points
- **Player death**: Game over (restart prompt)

## Technical Implementation

### New Files
- `scenes/enemy.tscn` - Enemy scene
- `scripts/enemy.gd` - Enemy logic
- `scenes/enemy_bullet.tscn` - Enemy bullet scene
- `scripts/enemy_bullet.gd` - Enemy bullet logic
- `scripts/game_manager.gd` - Game state management

### Modified Files
- `scenes/main.tscn` - Add spawn timer, game manager
- `scripts/player.gd` - Add health, invulnerability
- `project.godot` - Input actions if needed

## Acceptance Criteria
- [ ] Enemies spawn from right side at random Y positions
- [ ] Enemies move left at constant speed
- [ ] Enemies despawn when exiting left side
- [ ] Player bullets destroy enemies (+10 points)
- [ ] Enemies shoot at random intervals toward player
- [ ] Player has 3 health, takes damage on collision
- [ ] Game over when player health reaches 0
