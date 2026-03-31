# Enemy System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add enemy ships that spawn from right, move left, and shoot at random intervals. Player has health and can die.

**Architecture:** Create enemy scene, enemy bullet scene, and game manager. Modify player for health system.

**Tech Stack:** Godot 4.6, GDScript

---

### Task 1: Create Enemy Bullet Scene

**Files:**
- Create: `scripts/enemy_bullet.gd`
- Create: `scenes/enemy_bullet.tscn`

- [ ] **Step 1: Create enemy_bullet.gd script**

```gdscript
extends CharacterBody2D

var velocity = Vector2(-1, 0)
const BULLET_SPEED = 400.0

func _physics_process(delta):
    position += velocity * BULLET_SPEED * delta
    
    var viewport_rect = get_viewport_rect()
    if position.x < -50 or position.y < -50 or position.y > viewport_rect.size.y + 50:
        queue_free()
```

- [ ] **Step 2: Create enemy_bullet.tscn scene**

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/enemy_bullet.gd" id="1"]

[node name="EnemyBullet" type="CharacterBody2D"]
script = ExtResource("1")

[node name="Sprite2D" type="Sprite2D" parent="."]
modulate = Color(1, 0.3, 0.3, 1)
scale = Vector2(0.2, 0.2)

[node name="CollisionShape2D" type="CollisionShape2D"
shape = RectangleShape2D.new()
shape.size = Vector2(10, 10)
```

---

### Task 2: Create Enemy Ship Scene

**Files:**
- Create: `scripts/enemy.gd`
- Create: `scenes/enemy.tscn`

- [ ] **Step 1: Create enemy.gd script**

```gdscript
extends CharacterBody2D

const SPEED = 150.0
const ENEMY_BULLET_SCENE = preload("res://scenes/enemy_bullet.tscn")
const SHOOT_INTERVAL_MIN = 1.0
const SHOOT_INTERVAL_MAX = 3.0

var shoot_timer = 0.0
var next_shoot_time = 2.0

func _ready():
    _reset_shoot_timer()

func _physics_process(delta):
    velocity = Vector2(-SPEED, 0)
    move_and_slide()
    
    var viewport_rect = get_viewport_rect()
    if position.x < -50:
        queue_free()
    
    shoot_timer += delta
    if shoot_timer >= next_shoot_time:
        shoot()
        _reset_shoot_timer()

func _reset_shoot_timer():
    shoot_timer = 0.0
    next_shoot_time = randf_range(SHOOT_INTERVAL_MIN, SHOOT_INTERVAL_MAX)

func shoot():
    var player = get_tree().get_first_node_in_group("player")
    if player:
        var bullet = ENEMY_BULLET_SCENE.instantiate()
        bullet.position = position
        var direction = (player.position - position).normalized()
        bullet.velocity = direction
        get_parent().add_child(bullet)
```

- [ ] **Step 2: Create enemy.tscn scene**

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/enemy.gd" id="1"]

[node name="Enemy" type="CharacterBody2D"]
script = ExtResource("1")

[node name="Sprite2D" type="Sprite2D" parent="."]
modulate = Color(1, 0.3, 0.3, 1)
scale = Vector2(2, 2)

[node name="CollisionShape2D" type="CollisionShape2D"
shape = RectangleShape2D.new()
shape.size = Vector2(40, 30)

[node name="Area2D" type="Area2D" parent="."]

[node name="CollisionShape2D" type="CollisionShape2D" parent="Area2D"]
shape = RectangleShape2D.new()
shape.size = Vector2(40, 30)
```

---

### Task 3: Create Game Manager

**Files:**
- Create: `scripts/game_manager.gd`

- [ ] **Step 1: Create game_manager.gd script**

```gdscript
extends Node

var score = 0
var game_over = false

const ENEMY_SCENE = preload("res://scenes/enemy.tscn")
const SPAWN_INTERVAL = 2.5

var spawn_timer = 0.0
var spawn_delay = 1.0

func _ready():
    add_to_group("game_manager")

func _process(delta):
    if game_over:
        return
    
    spawn_timer += delta
    if spawn_timer >= spawn_delay:
        spawn_timer = 0.0
        spawn_enemy()

func spawn_enemy():
    var viewport_rect = get_viewport_rect()
    var spawn_x = viewport_rect.size.x + 50
    var margin = 80
    var ui_height = 150
    var spawn_y = randf_range(margin, viewport_rect.size.y - margin - ui_height)
    
    var enemy = ENEMY_SCENE.instantiate()
    enemy.position = Vector2(spawn_x, spawn_y)
    add_child(enemy)

func add_score(points):
    score += points

func game_over():
    game_over = true
    get_tree().paused = true
```

- [ ] **Step 2: Modify main.tscn to add game manager**

Add to main.tscn:
```
[node name="GameManager" type="Node" parent="."]
script = ExtResource("2")  # Add after creating game_manager.gd
```

---

### Task 4: Modify Player for Health System

**Files:**
- Modify: `scripts/player.gd`

- [ ] **Step 1: Add health and invulnerability variables**

After existing variables in player.gd:

```gdscript
# Health system
const MAX_HEALTH = 3
var health = MAX_HEALTH
var invulnerable = false
const INVULNERABILITY_DURATION = 1.5
var invulnerability_timer = 0.0
```

- [ ] **Step 2: Add player to group in _ready()**

In _ready(), add:

```gdscript
add_to_group("player")
```

- [ ] **Step 3: Add damage function**

Add at end of player.gd:

```gdscript
func take_damage():
    if invulnerable:
        return
    
    health -= 1
    invulnerable = true
    invulnerability_timer = INVULNERABILITY_DURATION
    
    if health <= 0:
        _die()

func _die():
    var game_manager = get_tree().get_first_node_in_group("game_manager")
    if game_manager:
        game_manager.game_over()
    queue_free()
```

- [ ] **Step 4: Update _physics_process() for invulnerability**

In _physics_process(), add at the end of the function:

```gdscript
if invulnerable:
    invulnerability_timer -= delta
    if invulnerability_timer <= 0:
        invulnerable = false
```

- [ ] **Step 5: Add collision detection**

Add to player.tscn an Area2D for collision, or use the existing CollisionShape2D. For simplicity, let's add a damage receiver function that enemies can call:

```gdscript
func _on_enemy_body_entered(body):
    if body.is_in_group("enemy"):
        take_damage()
```

Note: This requires adding an Area2D to player.tscn. For now, we'll handle collision differently - check in enemy.gd when it collides with player.

---

### Task 5: Handle Collisions

**Files:**
- Modify: `scripts/enemy.gd`

- [ ] **Step 1: Add collision handling in enemy.gd**

In _physics_process(), add collision check:

```gdscript
func _physics_process(delta):
    velocity = Vector2(-SPEED, 0)
    move_and_slide()
    
    # Check collision with player
    var player = get_tree().get_first_node_in_group("player")
    if player:
        var player_pos = player.position
        var enemy_pos = position
        var distance = enemy_pos.distance_to(player_pos)
        if distance < 40:
            player.take_damage()
            queue_free()
    
    var viewport_rect = get_viewport_rect()
    if position.x < -50:
        queue_free()
    
    shoot_timer += delta
    if shoot_timer >= next_shoot_time:
        shoot()
        _reset_shoot_timer()
```

- [ ] **Step 2: Handle enemy bullet collision**

Modify enemy_bullet.gd to check collision with player:

```gdscript
extends CharacterBody2D

var velocity = Vector2(-1, 0)
const BULLET_SPEED = 400.0

func _physics_process(delta):
    var movement = velocity * BULLET_SPEED * delta
    position += movement
    
    var player = get_tree().get_first_node_in_group("player")
    if player:
        var distance = position.distance_to(player.position)
        if distance < 20:
            player.take_damage()
            queue_free()
            return
    
    var viewport_rect = get_viewport_rect()
    if position.x < -50 or position.y < -50 or position.y > viewport_rect.size.y + 50:
        queue_free()
```

- [ ] **Step 3: Handle player bullet destroying enemy**

Modify bullet.gd to check collision with enemy:

```gdscript
extends CharacterBody2D

var velocity = Vector2(1, 0)

func _physics_process(delta):
    var movement = velocity * delta
    position += movement
    
    var enemies = get_tree().get_nodes_in_group("enemy")
    for enemy in enemies:
        if position.distance_to(enemy.position) < 30:
            enemy.queue_free()
            var game_manager = get_tree().get_first_node_in_group("game_manager")
            if game_manager:
                game_manager.add_score(10)
            queue_free()
            return
    
    var viewport_rect = get_viewport_rect()
    if position.x > viewport_rect.size.x + 50:
        queue_free()
```

---

### Task 6: Update Main Scene

**Files:**
- Modify: `scenes/main.tscn`

- [ ] **Step 1: Add GameManager to main.tscn**

```
[gd_scene load_steps=3 format=3]

[ext_resource type="PackedScene" path="res://scenes/player.tscn" id="1"]
[ext_resource type="Script" path="res://scripts/game_manager.gd" id="2"]

[node name="Main" type="Node2D"]

[node name="Player" parent="." instance=ExtResource("1")]

[node name="GameManager" type="Node" parent="."]
script = ExtResource("2")
```

---

### Task 7: Test Enemy System

**Files:**
- N/A

- [ ] **Step 1: Run project**

Open Godot, run with F5

- [ ] **Step 2: Verify enemy spawning**

- Enemies should appear from right side
- Random Y positions within play area
- Spawn every ~2.5 seconds

- [ ] **Step 3: Verify enemy movement**

- Enemies move left at constant speed
- Enemies disappear when exiting left side

- [ ] **Step 4: Verify enemy shooting**

- Enemies shoot toward player at random intervals (1-3 seconds)

- [ ] **Step 5: Verify collision**

- Player bullets destroy enemies (+10 points)
- Enemy collision damages player
- Enemy bullet collision damages player

- [ ] **Step 6: Verify game over**

- Player has 3 health
- When health reaches 0, game pauses/messages

---

## Acceptance Criteria Checklist

- [ ] Enemies spawn from right side at random Y positions
- [ ] Enemies move left at constant speed
- [ ] Enemies despawn when exiting left side
- [ ] Player bullets destroy enemies (+10 points)
- [ ] Enemies shoot at random intervals toward player
- [ ] Player has 3 health, takes damage on collision
- [ ] Game over when player health reaches 0
