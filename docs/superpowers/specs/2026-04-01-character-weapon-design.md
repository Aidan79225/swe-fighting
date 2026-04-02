# Character & Weapon Design Spec

## Project: Castle Crashers-style Beat 'em Up

**Date:** 2026-04-01

---

## Overview

Add a visual character and default weapon (greatsword) to replace the current placeholder rectangles.

---

## Character Design

### Male Software Engineer

**Clothing:**
- White short-sleeve dress shirt (with collar)
- Dark blue denim jeans
- Brown leather belt
- Black shoes

**Appearance:**
- Simple geometric face with glasses
- Short hair (dark brown/black)
- Default height ~60px

---

## Weapon Design

### Greatsword (One-handed, Wide Blade)

**Style:**
- Single-handed sword with extra-wide blade
- Black handle with decorative pommel
- Silver-grey blade (wide, ~20px at widest)
- Total length reaches waist level (~40-50px)

**Colors:**
- Handle: Black (#1a1a1a)
- Guard: Silver-grey (#888888)
- Blade: Silver-grey gradient (#aaaaaa to #666666)

---

## Implementation Notes

- Replace `Sprite2D` ColorRect with proper sprite drawing
- Keep current swing attack logic unchanged
- Weapon follows player direction
- Maintain current hitbox behavior
