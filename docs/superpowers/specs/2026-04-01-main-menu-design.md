# Main Menu Specification

## Overview
Create a main menu scene that displays on game start, with airplane preview on the left and menu options on the right.

## Requirements

### Layout
- **Left half**: Airplane sprite display (player aircraft)
- **Right half**: Menu options (VBoxContainer)
- **Background**: Dark semi-transparent or solid color

### Menu Options
1. **開始遊戲 (Start Game)** - Transitions to game scene
2. **調整武器 (Weapon Setup)** - Placeholder (not implemented yet)
3. **結束 (Exit)** - Closes the game

### Technical Implementation
- Create `scenes/menu.tscn` - Main menu scene
- Create `scripts/menu.gd` - Menu logic
- Modify `project.godot` to set menu as main scene

## Acceptance Criteria
- [ ] Menu displays on game start
- [ ] Left side shows airplane
- [ ] Right side shows 3 menu buttons
- [ ] "Start Game" button loads game scene
- [ ] "Exit" button closes game
- [ ] "Weapon Setup" button shows placeholder message or does nothing
