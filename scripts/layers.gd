class_name Layers
## Collision layers, matching the names in the project settings.

const WORLD := 1 << 0
const PLAYER := 1 << 1
const MONSTER := 1 << 2
const MOVABLE := 1 << 3
const HIDING_PLACE := 1 << 4
const LIGHT := 1 << 5
const TRIGGER := 1 << 6

const SOLID := WORLD | MOVABLE
