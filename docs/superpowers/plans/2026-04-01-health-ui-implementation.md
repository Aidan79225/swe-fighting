# Health UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add health UI (hearts) in top-left corner showing player's current health.

**Architecture:** Create health UI scene with heart icons using HBoxContainer, update when player takes damage.

**Tech Stack:** Godot 4.6, GDScript

---

### Task 1: Create Heart Texture

**Files:**
- Create: `textures/heart.svg`

- [ ] **Step 1: Create heart.svg texture**

```xml
<svg width="32" height="32" viewBox="0 0 32 32" xmlns="http://www.w3.org/2000/svg">
  <path d="M16 28l-1.5-1.3C7.2 20.2 2 15.5 2 9.8 2 5.1 5.6 1.5 10.3 1.5c2.7 0 5.2 1.3 6.7 3.3L16 4l-1-1.2C13.5 2.8 11 1.5 8.3 1.5 3.6 1.5 0 5.1 0 9.8c0 5.7 5.2 10.4 12.5 16.9L16 28z" fill="#e74c3c"/>
</svg>
```

---

### Task 2: Create Health UI Script

**Files:**
- Create: `scripts/health_ui.gd`

- [ ] **Step 1: Create health_ui.gd script**

```gdscript
extends HBoxContainer

const HEART_SCENE = preload("res://scenes/heart.tscn")
const MAX_HEARTS = 3

func _ready():
    update_hearts(MAX_HEARTS)

func update_hearts(current_health):
    for child in get_children():
        child.queue_free()
    
    for i in range(current_health):
        var heart = TextureRect.new()
        heart.texture = load("res://textures/heart.svg")
        heart.custom_minimum_size = Vector2(32, 32)
        add_child(heart)
```

---

### Task 3: Create Heart Scene

**Files:**
- Create: `scenes/heart.tscn`

- [ ] **Step 1: Create heart.tscn scene**

```
[gd_scene format=3]

[node name="Heart" type="TextureRect"]
custom_minimum_size = Vector2(32, 32)
```

---

### Task 4: Add Health UI to Main Scene

**Files:**
- Modify: `scenes/main.tscn`

- [ ] **Step 1: Update main.tscn with health UI**

```
[gd_scene load_steps=4 format=3]

[ext_resource type="PackedScene" path="res://scenes/player.tscn" id="1"]
[ext_resource type="Script" path="res://scripts/game_manager.gd" id="2"]
[ext_resource type="Script" path="res://scripts/health_ui.gd" id="3"]

[node name="Main" type="Node2D"]

[node name="Player" parent="." instance=ExtResource("1")]

[node name="GameManager" type="Node" parent="."]
script = ExtResource("2")

[node name="HealthUI" type="HBoxContainer" parent="."]
offset_right = 120.0
offset_bottom = 40.0
script = ExtResource("3")
```

- [ ] **Step 2: Configure Health UI position**

Add to main.tscn - the HealthUI should have proper anchors:
```
[node name="HealthUI" type="HBoxContainer" parent="."]
anchors_preset = 1
anchor_left = 1.0
anchor_right = 1.0
offset_left = -140.0
offset_top = 20.0
offset_right = -20.0
offset_bottom = 60.0
grow_horizontal = 0
script = ExtResource("3")
```

---

### Task 5: Connect Health UI to Player

**Files:**
- Modify: `scripts/player.gd`

- [ ] **Step 1: Add signal for health change in player.gd**

Add after the health variables:

```gdscript
signal health_changed(new_health)
```

- [ ] **Step 2: Emit signal when taking damage**

In take_damage() function, add at the end before the health check:

```gdscript
func take_damage():
    if invulnerable:
        return
    
    health -= 1
    invulnerable = true
    invulnerability_timer = INVULNERABILITY_DURATION
    health_changed.emit(health)
    
    if health <= 0:
        _die()
```

- [ ] **Step 3: Update health_ui.gd to connect to player**

Update health_ui.gd:

```gdscript
extends HBoxContainer

const HEART_SCENE = preload("res://scenes/heart.tscn")
const MAX_HEARTS = 3

var player = null

func _ready():
    update_hearts(MAX_HEARTS)
    await get_tree().process_frame
    player = get_tree().get_first_node_in_group("player")
    if player:
        player.health_changed.connect(_on_player_health_changed)

func _on_player_health_changed(new_health):
    update_hearts(new_health)

func update_hearts(current_health):
    for child in get_children():
        child.queue_free()
    
    for i in range(current_health):
        var heart = TextureRect.new()
        heart.texture = load("res://textures/heart.svg")
        heart.custom_minimum_size = Vector2(32, 32)
        add_child(heart)
```

---

### Task 6: Test Health UI

**Files:**
- N/A

- [ ] **Step 1: Run project**

Open Godot, run with F5

- [ ] **Step 2: Verify health display**

- 3 hearts visible in top-left corner
- Hearts decrease when player takes damage
- UI updates in real-time

---

## Acceptance Criteria Checklist

- [ ] Hearts displayed in top-left corner
- [ ] Shows 3 hearts initially
- [ ] Hearts decrease when player takes damage
- [ ] Hearts update in real-time
