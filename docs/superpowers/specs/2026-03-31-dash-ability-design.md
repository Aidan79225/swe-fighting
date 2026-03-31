# Dash Ability - Sprint Feature Specification

## Overview
Add a dash/sprint ability to the player plane that allows brief bursts of increased speed in the current movement direction.

## Requirements

### Core Mechanics
- **Trigger**: Shift key press
- **Direction**: Current movement direction (if stationary, default to right)
- **Speed**: 2.5x normal movement speed
- **Duration**: 0.2 seconds
- **Cooldown**: 2 seconds

### Behavior
1. When Shift is pressed and cooldown is ready:
   - Set speed to 2.5x normal
   - Move in current direction for 0.2 seconds
   - After 0.2 seconds, return to normal speed
   - Start 2 second cooldown
2. During dash:
   - Ignore normal input (lock current direction)
   - Visual feedback (optional: color change or trail)
3. Cooldown indicator:
   - Cannot dash again until cooldown expires

## Technical Implementation

### Player Script Changes
- Add dash state machine (normal/dashing)
- Add constants: DASH_SPEED_MULTIPLIER, DASH_DURATION, DASH_COOLDOWN
- Add cooldown timer
- Handle Shift input in _input()

### Input Mapping
- Add "dash" action in project.godot (Shift key)

## Acceptance Criteria
- [ ] Pressing Shift triggers dash in current direction
- [ ] Dash lasts 0.2 seconds
- [ ] Speed during dash is 2.5x normal
- [ ] 2 second cooldown prevents rapid dashing
- [ ] If not moving, dash goes right by default
- [ ] Player cannot move outside screen boundaries during dash
