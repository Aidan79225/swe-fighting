# Tyrian-like Shooter - Moving Plane Prototype Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create an executable Godot 4.6 project with a player plane that moves within bounded screen area and shoots projectiles.

**Architecture:** Use Godot's 2D engine with CharacterBody2D for player. Scenes define game objects. Input handled via _input() and _physics_process().

**Tech Stack:** Godot 4.6, GDScript

---

### Task 1: Create Godot Project Structure

**Files:**
- Create: `project.godot` (project configuration)
- Create: `icon.svg` (placeholder icon)

- [ ] **Step 1: Create project.godot**

```ini
; config_version=5 is required for Godot 4.x
config_version=5

[application]

config/name="Tyrian-like Shooter"
run/main_scene="res://scenes/main.tscn"
config/features=PackedStringArray("4.6", "GL Compatibility")
config/icon="res://icon.svg"

[display]

window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
```

- [ ] **Step 2: Create placeholder icon.svg**

```xml
<svg height="128" width="128" xmlns="http://www.w3.org/2000/svg">
  <rect width="128" height="128" fill="#2a2a2a"/>
  <text x="64" y="64" fill="#fff" text-anchor="middle" dominant-baseline="middle">Tyrian</text>
</svg>
```

- [ ] **Step 3: Verify Godot can open project**

Run: Open Godot 4.6, import project, verify no errors
Expected: Project loads without errors

---

### Task 2: Create Player Plane Scene

**Files:**
- Create: `scenes/player.tscn` (player scene)
- Create: `scenes/main.tscn` (main scene)
- Create: `scenes/bullet.tscn` (bullet scene)

- [ ] **Step 1: Create player.gd script**

```gdscript
extends CharacterBody2D

const SPEED = 400.0
const BULLET_SPEED = 800.0
const BULLET_SCENE = preload("res://scenes/bullet.tscn")

var shoot_direction = Vector2(1, 0)
var is_shooting = false

func _ready():
    position = Vector2(200, 300)

func _physics_process(delta):
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    velocity = direction * SPEED
    move_and_slide()
    
    var viewport_rect = get_viewport_rect()
    var margin = 50
    var ui_height = 150
    position.x = clamp(position.x, margin, viewport_rect.size.x - margin)
    position.y = clamp(position.y, margin, viewport_rect.size.y - margin - ui_height)
    
    if is_shooting:
        shoot()

func _input(event):
    if event.is_action_pressed("ui_accept") or event.is_action_pressed("shoot"):
        is_shooting = true
    if event.is_action_released("ui_accept") or event.is_action_released("shoot"):
        is_shooting = false

func shoot():
    var bullet = BULLET_SCENE.instantiate()
    bullet.position = position + Vector2(30, 0)
    bullet.velocity = Vector2(BULLET_SPEED, 0)
    get_parent().add_child(bullet)
```

- [ ] **Step 2: Create player.tscn scene**

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/player.gd" id="1"]

[node name="Player" type="CharacterBody2D"]
script = ExtResource("1")

[node name="Sprite2D" type="Sprite2D"]
modulate = Color(0.3, 0.7, 1, 1)
scale = Vector2(2, 2)

[node name="CollisionShape2D" type="CollisionShape2D"
shape = RectangleShape2D.new()
shape.size = Vector2(40, 30)
```

- [ ] **Step 3: Create bullet.gd script**

```gdscript
extends CharacterBody2D

var velocity = Vector2(1, 0)

func _physics_process(delta):
    position += velocity * delta
    var viewport_rect = get_viewport_rect()
    if position.x > viewport_rect.size.x + 50:
        queue_free()
```

- [ ] **Step 4: Create bullet.tscn scene**

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/bullet.gd" id="1"]

[node name="Bullet" type="CharacterBody2D"]
script = ExtResource("1")

[node name="Sprite2D" type="Sprite2D" parent="."]
modulate = Color(1, 1, 0, 1)
scale = Vector2(0.3, 0.1)

[node name="CollisionShape2D" type="CollisionShape2D"
shape = RectangleShape2D.new()
shape.size = Vector2(20, 5)
```

- [ ] **Step 5: Create main.tscn scene**

```
[gd_scene load_steps=2 format=3]

[ext_resource type="PackedScene" path="res://scenes/player.tscn" id="1"]

[node name="Main" type="Node2D"]

[node name="Player" parent="." instance=ExtResource("1")]
```

- [ ] **Step 6: Create scripts directory structure**

Ensure directories exist:
- scripts/
- scenes/

---

### Task 3: Configure Input Map

**Files:**
- Modify: `project.godot`

- [ ] **Step 1: Add shoot input action**

Open project.godot and add:

```ini
[input]

shoot = {
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":0,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":90,"key_label":0,"unicode":122,"location":0,"echo":false,"script":null)
]
}
```

---

### Task 4: Verify and Build

**Files:**
- N/A

- [ ] **Step 1: Run project in Godot**

Open project in Godot 4.6, press F5 to run
Expected: 
- Player plane visible in center-left of screen
- WASD/Arrow keys move plane within bounds (respecting UI margin)
- Space/Z key fires bullets moving right
- Project runs without errors

- [ ] **Step 2: Test movement boundaries**

Verify:
- Player cannot move past left/right/top screen edges
- Player cannot move past bottom (150px from bottom reserved)
- Movement is smooth and responsive

- [ ] **Step 3: Test shooting**

Verify:
- Holding Space or Z fires bullets
- Bullets travel right and despawn off-screen
- Shooting rate is reasonable (not every frame)

---

## Next Steps

After this prototype works, potential enhancements:
- Multiple bullet patterns
- Enemy ships
- Background scrolling
- Sound effects
