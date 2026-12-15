class_name GameConfig
extends RefCounted
## All balance numbers and content lists live here, so tuning the economy
## never requires touching gameplay code.

# --- Building layout -------------------------------------------------------
const COLUMNS: int = 3
const MAX_FLOORS: int = 5
const START_FLOORS: int = 1
## Price to unlock each floor. Index 0 is floor 1 (free).
const FLOOR_UNLOCK_COST: Array[int] = [0, 600, 1800, 4500, 10000]

# --- Economy ---------------------------------------------------------------
const START_MONEY: float = 500.0
const ROOM_BUILD_COST: float = 200.0
const MAX_ROOM_LEVEL: int = 3

## Rent and upkeep are per game minute (real minute at 1x speed).
const BASE_RENT_PER_MIN: float = 60.0
const RENT_GROWTH: float = 1.6          # rent = base * growth^(level-1)
const BASE_UPKEEP_PER_MIN: float = 12.0
const UPKEEP_GROWTH: float = 1.4
const BASE_UPGRADE_COST: float = 250.0
const UPGRADE_GROWTH: float = 2.0       # cost = base * growth^(level-1)

# --- Saving ----------------------------------------------------------------
const SAVE_PATH: String = "user://save.json"
const SAVE_VERSION: int = 1
const AUTOSAVE_INTERVAL: float = 10.0

# --- Content ---------------------------------------------------------------
## weight: spawn chance relative to the other pets.
## rent_mult / upkeep_mult / upgrade_mult: per-pet economy modifiers.
## colors: coat variants (used by placeholder art and by pets/<type>_<n>.png).
const PETS: Dictionary = {
	"cat": {
		"label": "Cat",
		"weight": 50,
		"rent_mult": 1.0,
		"upkeep_mult": 0.8,
		"upgrade_mult": 1.0,
		"perk": "Lower upkeep",
		"colors": [Color("e8a35c"), Color("9a9a9a"), Color("f2efe6")],
	},
	"dog": {
		"label": "Dog",
		"weight": 35,
		"rent_mult": 1.2,
		"upkeep_mult": 1.0,
		"upgrade_mult": 1.0,
		"perk": "Higher rent",
		"colors": [Color("b98b5e"), Color("3f3a37"), Color("e9d8b4")],
	},
	"rabbit": {
		"label": "Rabbit",
		"weight": 15,
		"rent_mult": 1.1,
		"upkeep_mult": 0.9,
		"upgrade_mult": 0.85,
		"perk": "Cheaper upgrades",
		"colors": [Color("f5f5f5"), Color("c9b79c"), Color("8a7f78")],
	},
}

const TENANT_NAMES: Array[String] = [
	"Rina", "Budi", "Maya", "Dimas", "Sari", "Andi", "Lia", "Raka",
	"Nadia", "Fajar", "Putri", "Bayu", "Citra", "Dewi", "Eko", "Wulan",
]

const PET_NAMES: Array[String] = [
	"Mochi", "Boba", "Milo", "Luna", "Coco", "Ollie", "Nala", "Choco",
	"Pudding", "Bella", "Simba", "Daisy", "Oreo", "Peanut", "Latte", "Biscuit",
]
