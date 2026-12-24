-- place turtle facing north, away from any chunk borders
-- turtle should face directly into the left side of a double chest (chest facing north/south)
-- script iterates through all slots to refuel on startup
-- manual restart needed if turtle runs out of fuel

-- config
STARTING_Y = 79
TARGET_Y = 16
CHUNK_RADIUS = 5
ORES = {
  'minecraft:coal_ore',
  'minecraft:deepslate_coal_ore',
  'minecraft:iron_ore',
  'minecraft:deepslate_iron_ore',
  'minecraft:copper_ore',
  'minecraft:deepslate_copper_ore',
  'minecraft:gold_ore',
  'minecraft:deepslate_gold_ore',
  'minecraft:redstone_ore',
  'minecraft:deepslate_redstone_ore',
  'minecraft:emerald_ore',
  'minecraft:deepslate_emerald_ore',
  'minecraft:diamond_ore',
  'minecraft:deepslate_diamond_ore',
  'minecraft:nether_gold_ore',
  'minecraft:nether_quartz_ore',
  'minecraft:ancient_debris',
  'kubejs:lead_ore',
  'kubejs:nether_lead_ore',
  'oreganized:deepslate_lead_ore',
  'create:zinc_ore',
  'create:deepslate_zinc_ore',
  'oreganized:silver_ore',
  'oreganized:deepslate_silver_ore',
  'kubejs:deposit',
  'kubejs:deepslate_deposit',
  'kubejs:blackstone_deposit',
}

-- variables
TARGET_DEPTH = TARGET_Y - STARTING_Y
MAX_DEPTH = -59
MAX_LENGTH = 16 * CHUNK_RADIUS
MAX_COLS = math.floor(MAX_LENGTH / 2)
MAX_ROWS = math.floor((TARGET_Y - MAX_DEPTH) / 2)

-- functions
local function readProperty(property)
  local file = fs.open(property, 'r')
  local output = file.readLine()
  file.close()
  return tonumber(output)
end

local function writeProperty(property, value)
  local file = fs.open(property, 'w')
  file.write(value)
  file.close()
end

local function createProperty(property, value)
  if value == nil then value = 0 end
  if not fs.exists(property) then writeProperty(property, value) end
end

local function turn(side)
  local d = readProperty 'prop/direction'
  if side == 'left' then
    writeProperty('prop/direction', (d + 3) % 4)
    turtle.turnLeft()
  elseif side == 'right' then
    writeProperty('prop/direction', (d + 5) % 4)
    turtle.turnRight()
  end
end

local function faceDirection(targetDirection)
  local currentDirection = readProperty 'prop/direction'
  if currentDirection == targetDirection then
    return
  elseif (currentDirection + 3) % 4 == targetDirection then
    turn 'left'
  elseif (currentDirection + 5) % 4 == targetDirection then
    turn 'right'
  else
    turn 'right'
    turn 'right'
  end
end

local function inspectAround()
  faceDirection(1)
  local inspect = { turtle.inspect() }
  local inspectUp = { turtle.inspectUp() }
  local inspectDown = { turtle.inspectDown() }
  for _, ore in ipairs(ORES) do
    if inspect[2].name == ore then turtle.dig() end
    if inspectUp[2].name == ore then turtle.digUp() end
    if inspectDown[2].name == ore then turtle.digDown() end
  end
end

local function clearForward()
  while turtle.detect() do
    turtle.dig()
  end
end

local function move(axis, shouldInspect)
  if turtle.getFuelLevel() == 0 then error 'Out of fuel' end
  if shouldInspect == nil then shouldInspect = true end
  local x = readProperty 'prop/pos_x'
  local y = readProperty 'prop/pos_y'
  local z = readProperty 'prop/pos_z'
  local sync = true
  if readProperty 'prop/fuel' > turtle.getFuelLevel() then sync = false end
  if axis == '+x' then
    faceDirection(1)
    if shouldInspect then
      inspectAround()
      faceDirection(1)
    end
    clearForward()
    if sync then turtle.forward() end
    writeProperty('prop/pos_x', x + 1)
  elseif axis == '-x' then
    faceDirection(3)
    if shouldInspect then
      inspectAround()
      faceDirection(3)
    end
    clearForward()
    if sync then turtle.forward() end
    writeProperty('prop/pos_x', x - 1)
  elseif axis == '+y' then
    turtle.digUp()
    if sync then turtle.up() end
    writeProperty('prop/pos_y', y + 1)
  elseif axis == '-y' then
    turtle.digDown()
    if sync then turtle.down() end
    writeProperty('prop/pos_y', y - 1)
  elseif axis == '+z' then
    faceDirection(2)
    if shouldInspect then
      inspectAround()
      faceDirection(2)
    end
    clearForward()
    if sync then turtle.forward() end
    writeProperty('prop/pos_z', z + 1)
  elseif axis == '-z' then
    faceDirection(0)
    if shouldInspect then
      inspectAround()
      faceDirection(0)
    end
    clearForward()
    if sync then turtle.forward() end
    writeProperty('prop/pos_z', z - 1)
  end
  writeProperty('prop/fuel', turtle.getFuelLevel())
end

local function moveToColumn(row, col)
  local shouldWrite = true
  if col == nil then
    col = 0
    shouldWrite = false
  end
  local x = readProperty 'prop/pos_x'
  local offset = 0
  if row % 2 == 1 then offset = 1 end
  if col * 2 >= x then
    for _ = x + 1, col * 2 + offset do
      move('+x', false)
    end
  else
    for _ = x - 1, col * 2 + offset, -1 do
      move('-x', false)
    end
  end
  if shouldWrite then writeProperty('prop/col', col) end
end

local function moveToRow(row)
  local y = readProperty 'prop/pos_y'
  local r = readProperty 'prop/row'
  if row > -1 then
    if row >= r then
      for _ = y - 1, TARGET_DEPTH - row * 2, -1 do
        move '-y'
      end
    else
      for _ = y + 1, TARGET_DEPTH - row * 2 do
        move '+y'
      end
    end
  else
    for _ = y + 1, 0 do
      move '+y'
    end
  end
  writeProperty('prop/row', row)
end

local function branchDirection(direction, shouldInspect)
  local z = readProperty 'prop/pos_z'
  local advance = 1
  if shouldInspect == false then advance = 0 end
  if direction == 0 then
    for _ = z - 1, -MAX_LENGTH * advance, -1 do
      move('-z', shouldInspect)
    end
    if shouldInspect ~= false then
      inspectAround()
      faceDirection(2)
    end
  elseif direction == 2 then
    for _ = z + 1, MAX_LENGTH * advance do
      move('+z', shouldInspect)
    end
    if shouldInspect ~= false then
      inspectAround()
      faceDirection(0)
    end
  end
end

local function refuel(shouldDeposit)
  if shouldDeposit == nil then shouldDeposit = true end
  for i = 1, 16 do
    turtle.select(i)
    turtle.refuel()
    if shouldDeposit then
      faceDirection(0)
      turtle.drop()
    end
  end
end

local function main()
  refuel(false)
  local r = readProperty 'prop/row'
  local s = readProperty 'prop/state'
  if r < 0 then r = math.abs(r) - 1 end
  for i = r, MAX_ROWS do
    writeProperty('prop/row', i)
    local c = readProperty 'prop/col'
    for j = c, MAX_COLS do
      writeProperty('prop/col', j)
      if s == 0 then
        moveToRow(i)
        writeProperty('prop/state', 1)
        s = readProperty 'prop/state'
      end
      if s == 1 then
        moveToColumn(i, j)
        writeProperty('prop/state', 2)
        s = readProperty 'prop/state'
      end
      if s == 2 then
        branchDirection(0)
        writeProperty('prop/state', 3)
        s = readProperty 'prop/state'
      end
      if s == 3 then
        branchDirection(2, false)
        writeProperty('prop/state', 4)
        s = readProperty 'prop/state'
      end
      if s == 4 then
        branchDirection(2)
        writeProperty('prop/state', 5)
        s = readProperty 'prop/state'
      end
      if s == 5 then
        branchDirection(0, false)
        writeProperty('prop/state', 6)
        s = readProperty 'prop/state'
      end
      if s == 6 then
        if j % 3 == 0 or i == MAX_ROWS and j == MAX_COLS then moveToColumn(i) end
        writeProperty('prop/state', 7)
        s = readProperty 'prop/state'
      end
      if s == 7 then
        if j % 3 == 0 or i == MAX_ROWS and j == MAX_COLS then
          moveToRow(-i - 1)
          refuel()
        end
        writeProperty('prop/state', 0)
        s = readProperty 'prop/state'
      end
    end
    writeProperty('prop/col', -MAX_COLS)
  end
end

-- properties
createProperty 'prop/direction'
createProperty 'prop/pos_x'
createProperty 'prop/pos_y'
createProperty 'prop/pos_z'
createProperty 'prop/fuel'
createProperty('prop/col', -MAX_COLS)
createProperty 'prop/row'
createProperty 'prop/state'

-- main
main()
