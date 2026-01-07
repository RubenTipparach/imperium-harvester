-- Dune: Spice Imperium - Configuration
-- Constants and balance values

-- Screen dimensions
SW, SH = 480, 270

-- Planet geometry
-- We want to see the TOP of a planet (like looking down at it from space)
-- The visible hemisphere curves AWAY from us (down the screen)
-- Center is BELOW the visible area so we see the top dome
PLANET_CENTER_X = 240
PLANET_CENTER_Y = 350       -- Center below screen so we see top hemisphere
PLANET_RADIUS = 230         -- Large radius to fill the view
HORIZON_Y = 120             -- Where planet meets space (top of visible planet)

-- Full Picotron 32-color palette
-- Row 1 (0-15): Classic PICO-8 style
COL_BLACK = 0        -- #000000
COL_DARK_BLUE = 1    -- #1d2b53
COL_DARK_PURPLE = 2  -- #7e2553
COL_DARK_GREEN = 3   -- #008751
COL_BROWN = 4        -- #ab5236
COL_DARK_GRAY = 5    -- #5f574f
COL_LIGHT_GRAY = 6   -- #c2c3c7
COL_WHITE = 7        -- #fff1e8
COL_RED = 8          -- #ff004d
COL_ORANGE = 9       -- #ffa300
COL_YELLOW = 10      -- #ffec27
COL_GREEN = 11       -- #00e436
COL_BLUE = 12        -- #29adff
COL_LAVENDER = 13    -- #83769c
COL_PINK = 14        -- #ff77a8
COL_PEACH = 15       -- #ffccaa

-- Row 2 (16-31): Extended palette
COL_NAVY = 16        -- #1c5eac
COL_TEAL = 17        -- #00a5a1
COL_PURPLE = 18      -- #754e97
COL_DARK_TEAL = 19   -- #125359
COL_RUST = 20        -- #742f29
COL_DARK_PLUM = 21   -- #492d38
COL_TAN = 22         -- #a28879
COL_LIGHT_PINK = 23  -- #ffacc5
COL_CRIMSON = 24     -- #c3004c
COL_BURNT_ORANGE = 25 -- #eb6b00
COL_LIME = 26        -- #90ec42
COL_SEA_GREEN = 27   -- #00b251
COL_SKY = 28         -- #64dff6
COL_LILAC = 29       -- #bd9adf
COL_MAGENTA = 30     -- #e40dab
COL_SALMON = 31      -- #ff856d

-- UI Theme Colors (consistent look)
UI_COL_BG = COL_DARK_BLUE         -- Main UI background
UI_COL_BG_DARK = COL_BLACK        -- Darker background/shadows
UI_COL_BORDER = COL_NAVY          -- Panel borders
UI_COL_TEXT = COL_WHITE           -- Primary text
UI_COL_TEXT_DIM = COL_LIGHT_GRAY  -- Secondary text
UI_COL_TEXT_DISABLED = COL_DARK_GRAY

-- Button Colors
UI_BTN_PRIMARY = COL_NAVY         -- Main action buttons
UI_BTN_PRIMARY_HOVER = COL_BLUE   -- Hover state
UI_BTN_SECONDARY = COL_DARK_GRAY  -- Secondary buttons
UI_BTN_DANGER = COL_RUST          -- Dangerous actions
UI_BTN_DANGER_HOVER = COL_RED
UI_BTN_SUCCESS = COL_DARK_GREEN   -- Positive actions
UI_BTN_SUCCESS_HOVER = COL_GREEN
UI_BTN_DISABLED = COL_DARK_GRAY

-- Resource Colors
UI_COL_SPICE = COL_ORANGE         -- Spice resource
UI_COL_CREDITS = COL_LIME         -- Credits/money
UI_COL_HEALTH = COL_GREEN         -- Health bars
UI_COL_DAMAGE = COL_RED           -- Damage/danger
UI_COL_WARNING = COL_YELLOW       -- Warnings

-- Unit Type Colors
UI_COL_HARVESTER = COL_TAN        -- Harvesters
UI_COL_MERCENARY = COL_SEA_GREEN  -- Mercenaries
UI_COL_SOLDIER = COL_BLUE         -- Soldiers
UI_COL_FIGHTER = COL_SKY          -- Fighters
UI_COL_SATELLITE = COL_LILAC      -- Satellites

-- Research Panel Colors
UI_COL_RESEARCH_BG = COL_DARK_PLUM
UI_COL_RESEARCH_BORDER = COL_PURPLE
UI_COL_RESEARCH_AVAILABLE = COL_TEAL
UI_COL_RESEARCH_LOCKED = COL_DARK_GRAY
UI_COL_RESEARCH_COMPLETE = COL_GREEN

-- Planet colors
PLANET_COL_LIGHT = 10    -- Yellow/tan at horizon
PLANET_COL_MID = 9       -- Orange main body
PLANET_COL_DARK = 4      -- Brown shadows
PLANET_COL_ROCK = 5      -- Dark gray rocks

-- Game balance - Resources
SPICE_PER_CLICK = 1
CLICK_COOLDOWN = 0       -- Frames between clicks (0 = no limit)

-- Game balance - Harvesters
HARVESTER_BASE_COST = 50
HARVESTER_COST_MULTIPLIER = 1.5
HARVESTER_SPEED = 0.002
HARVESTER_CAPACITY = 100
HARVESTER_HARVEST_RATE = 2
MAX_HARVESTERS_BASE = 3

-- Game balance - Combat (scaled for late game)
MERCENARY_COST = 50          -- Cheap early defense
MERCENARY_DURATION = 1800    -- 30 seconds at 60fps
SOLDIER_COST = 300           -- Permanent, more expensive
SOLDIER_UPKEEP = 2           -- Per second
FIGHTER_COST = 1500          -- Air superiority
BOMBER_COST = 4000           -- Heavy firepower
SATELLITE_COST = 8000        -- Orbital strike
SPACE_LASER_COST = 25000     -- Superweapon

-- Game balance - Waves
FIRST_WAVE_DELAY = 3600    -- 60 seconds before first wave (time to build up)
WAVE_BREAK_DURATION = 900  -- 15 seconds between waves
WAVE_WARNING_TIME = 180    -- 3 second warning
BASE_ENEMIES_PER_WAVE = 2  -- Start smaller
ENEMIES_PER_WAVE_SCALING = 1.15

-- Game balance - Corruption
CORRUPTION_PER_1000_SPICE = 1
MAX_CORRUPTION = 100

-- Game balance - Late game scaling
-- These costs scale exponentially for multiple purchases
HARVESTER_COST_SCALING = 1.8   -- Each harvester costs 80% more
SOLDIER_COST_SCALING = 1.3     -- Each soldier costs 30% more
FIGHTER_COST_SCALING = 1.5     -- Each fighter costs 50% more
BOMBER_COST_SCALING = 1.7      -- Each bomber costs 70% more

-- Visual settings
STAR_COUNT = 50
ROCK_COUNT_MIN = 8
ROCK_COUNT_MAX = 15
SPICE_DEPOSIT_COUNT = 5

-- UI Layout
UI_TOP_BAR_HEIGHT = 16
UI_BOTTOM_BAR_HEIGHT = 44

-- Playable area (between UI bars)
PLAY_AREA_TOP = UI_TOP_BAR_HEIGHT
PLAY_AREA_BOTTOM = SH - UI_BOTTOM_BAR_HEIGHT  -- 226

-- Angle limits to keep entities in visible hemisphere
-- angle: 0 = left edge, 0.5 = bottom center, 1 = right edge
-- Keep a margin from the edges so units are clearly visible
ANGLE_MIN = 0.1   -- Near left edge of visible planet arc
ANGLE_MAX = 0.9   -- Near right edge of visible planet arc

-- Debug settings
DEBUG_UNLOCK_ALL_PLANETS = true  -- Set to true to unlock all planets for testing
