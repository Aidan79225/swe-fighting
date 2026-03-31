# Health UI Specification

## Overview
Add health display (hearts) in top-left corner showing player's current health.

## Requirements

### UI Placement
- **Position**: Top-left corner
- **Margin**: 20px from edges

### Visual Design
- **Type**: Heart icons
- **Count**: 3 hearts (max health)
- **Color**: Red filled hearts for remaining health
- **Size**: 32x32 pixels per heart
- **Spacing**: 5px between hearts

### Behavior
- Display current health out of MAX_HEALTH (3)
- Hearts decrease as player takes damage
- When health = 0, UI shows no hearts (game already paused)

## Technical Implementation

### New Files
- `scenes/health_ui.tscn` - Health UI scene
- `scripts/health_ui.gd` - Health UI logic

### Modified Files
- `scenes/main.tscn` - Add health_ui instance

### Implementation
- Use HBoxContainer with TextureRect nodes
- Update hearts when player takes damage
- Listen to player health changes

## Acceptance Criteria
- [ ] Hearts displayed in top-left corner
- [ ] Shows 3 hearts initially
- [ ] Hearts decrease when player takes damage
- [ ] Hearts update in real-time
