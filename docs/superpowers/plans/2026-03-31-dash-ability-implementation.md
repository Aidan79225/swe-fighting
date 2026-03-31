# Dash Ability Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add dash/sprint ability to player plane - shift key triggers brief burst in current direction with 2 second cooldown.

**Architecture:** Modify player.gd to add dash state machine with timer-based cooldown.

**Tech Stack:** Godot 4.6, GDScript

---

### Task 1: Add Dash Input Mapping

**Files:**
- Modify: `project.godot`

- [ ] **Step 1: Add dash input action**

Open project.godot and add:

```ini
shoot = {
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":90,"key_label":0,"unicode":122,"location":0,"echo":false,"script":null)
]
}

dash = {
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194325,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
```

Note: Ensure this is added to the [input] section properly. The dash action maps to Shift key (physical_keycode:4194325).

---

### Task 2: Implement Dash Logic in Player Script

**Files:**
- Modify: `scripts/player.gd`

- [ ] **Step 1: Add dash constants and variables**

After the existing variables in player.gd, add:

```gdscript
# Dash ability
const DASH_SPEED_MULTIPLIER = 2.5
const DASH_DURATION = 0.2
const DASH_COOLDOWN = 2.0

var is_dashing = false
var dash_cooldown_timer = 0.0
var dash_direction = Vector2.RIGHT
```

- [ ] **Step 2: Modify _ready() to initialize timer**

Add at the end of _ready():

```gdscript
dash_cooldown_timer = 0.0
```

- [ ] **Step 3: Modify _physics_process() for dash logic**

Replace the current _physics_process() with:

```gdscript
func _physics_process(delta):
    if is_dashing:
        _process_dash(delta)
    else:
        _process_normal_movement(delta)
    
    _process_cooldown(delta)

func _process_normal_movement(delta):
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    
    if direction != Vector2.ZERO:
        dash_direction = direction
    
    velocity = direction * SPEED
    move_and_slide()
    
    _clamp_to_screen()
    
    if is_shooting:
        shoot()

func _process_dash(delta):
    velocity = dash_direction * SPEED * DASH_SPEED_MULTIPLIER
    move_and_slide()
    _clamp_to_screen()

func _process_cooldown(delta):
    if dash_cooldown_timer > 0:
        dash_cooldown_timer -= delta
```

- [ ] **Step 4: Add _clamp_to_screen() helper function**

Add after _input():

```gdscript
func _clamp_to_screen():
    var viewport_rect = get_viewport_rect()
    var margin = 50
    var ui_height = 150
    position.x = clamp(position.x, margin, viewport_rect.size.x - margin)
    position.y = clamp(position.y, margin, viewport_rect.size.y - margin - ui_height)
```

- [ ] **Step 5: Modify _input() for dash trigger**

Replace current _input() with:

```gdscript
func _input(event):
    if event.is_action_pressed("ui_accept") or event.is_action_pressed("shoot"):
        is_shooting = true
    if event.is_action_released("ui_accept") or event.is_action_released("shoot"):
        is_shooting = false
    
    if event.is_action_pressed("dash") and not is_dashing and dash_cooldown_timer <= 0:
        _start_dash()

func _start_dash():
    is_dashing = true
    dash_cooldown_timer = DASH_COOLDOWN
    
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if direction != Vector2.ZERO:
        dash_direction = direction
    else:
        dash_direction = Vector2.RIGHT
    
    await get_tree().create_timer(DASH_DURATION).timeout
    is_dashing = false
```

Note: The await creates the dash duration - after the timer expires, is_dashing becomes false.

---

### Task 3: Test Dash Implementation

**Files:**
- N/A

- [ ] **Step 1: Run project in Godot**

Open Godot, run project with F5

- [ ] **Step 2: Test dash behavior**

Verify:
- Press Shift: Player dashes in current direction
- Dash speed is noticeably faster (2.5x)
- Dash lasts ~0.2 seconds then returns to normal
- After dash, cannot dash again for 2 seconds
- If stationary when pressing Shift, dashes right
- Screen boundaries still enforced during dash

- [ ] **Step 3: Verify no errors**

Check console/output for any errors
Expected: No errors, clean execution

---

## Acceptance Criteria Checklist

- [ ] Pressing Shift triggers dash in current direction
- [ ] Dash lasts 0.2 seconds
- [ ] Speed during dash is 2.5x normal
- [ ] 2 second cooldown prevents rapid dashing
- [ ] If not moving, dash goes right by default
- [ ] Player cannot move outside screen boundaries during dash
