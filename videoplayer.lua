-- variables
local dfpwm = require 'cc.audio.dfpwm'
local decoder = dfpwm.make_decoder()
local monitor = peripheral.find 'monitor'
local speaker = peripheral.find 'speaker'
local videoFile = ...
if videoFile == nil then error 'No file argument!' end
if fs.exists(videoFile) then
  Video = io.open(videoFile, 'rb')
  local header = Video:read(60)
  local sig = header:byte(1) * 65536 + header:byte(2) * 256 + header:byte(3)
  if sig ~= 0x627632 then error 'Incompatible file!' end
  Width_2 = header:byte(4) * 256 + header:byte(5) / 2
  Height = header:byte(6) * 256 + header:byte(7)
  Framesize = Width_2 * Height
  Fps = header:byte(8)
  Colors = {}
  for i = 1, 16 do
    local r = header:byte(6 + i * 3)
    local g = header:byte(7 + i * 3)
    local b = header:byte(8 + i * 3)
    Colors[#Colors + 1] = r * 65536 + g * 256 + b
  end
  Audiosize = header:byte(57) * 16777216 + header:byte(58) * 65536 + header:byte(59) * 256 + header:byte(60)
  Audio = io.open(videoFile, 'rb')
  Audio:seek('end', -Audiosize)
else
  error 'File does not exist!'
end

-- lookup table for stringifying hexadecimals
local lut = {}
for i = 0, 255 do
  local hex = '0123456789ABCDEF'
  local high = math.floor(i / 16) + 1
  local low = (i % 16) + 1
  lut[i] = hex:sub(high, high) .. hex:sub(low, low)
end

-- lookup table for turning numbers to bytes
local toByte = {}
for i = 0, 255 do
  toByte[i] = string.char(i)
end

-- functions
local function applyPalette()
  for i = 1, 16 do
    monitor.setPaletteColor(2 ^ (i - 1), Colors[i])
  end
end

local function getRun(byte)
  local run
  if byte == 127 or byte == 255 then
    run = 126
    repeat
      byte = Video:read(1):byte(1)
      run = run + byte
    until byte ~= 255
  else
    if byte < 128 then
      run = byte
    else
      run = byte - 128
    end
  end
  return run
end

local function decodeRLE()
  local frame = {}
  local i = 1
  while i <= Framesize do
    local byte = Video:read(1):byte(1)
    if byte == nil then return nil end
    local run = getRun(byte)
    if byte < 128 then
      local decompressed = Video:read(run)
      for j = 1, run do
        frame[i] = toByte[decompressed:byte(j)]
        i = i + 1
      end
    else
      local decompressed = Video:read(1)
      for _ = 1, run do
        frame[i] = toByte[decompressed:byte(1)]
        i = i + 1
      end
    end
  end
  return table.concat(frame)
end

local function decodeDelta(previous, current)
  if previous == nil then return current end
  local decoded = {}
  for i = 1, Framesize do
    decoded[i] = toByte[bit.band(previous:byte(i) + current:byte(i), 0xFF)]
  end
  return table.concat(decoded)
end

local function loadFrame(frame)
  local loaded = {}
  for i = 1, Height do
    local line = frame:sub(1 + Width_2 * (i - 1), Width_2 * i)
    local blit = line:gsub('.', function(a) return lut[a:byte()] end)
    loaded[i] = blit
  end
  return loaded
end

local function renderFrame(frame)
  for i = 1, #frame do
    monitor.setCursorPos(1, i)
    monitor.blit(frame[i], frame[i], frame[i])
  end
end

local audioBuffered = 0
local function playVideo()
  applyPalette()
  monitor.setTextScale(0.5)
  local previous
  local i = 1
  while true do
    local current = decodeRLE()
    if current == nil then break end
    local delta = decodeDelta(previous, current)
    local loaded = loadFrame(delta)
    renderFrame(loaded)
    local expectedFrame = (audioBuffered / 48000 - 0.5) * Fps
    if expectedFrame < i then sleep(0.05) end
    previous = delta
    i = i + 1
  end
end

local function playAudio()
  local chunk = ''
  while true do
    chunk = Audio:read(1024)
    if chunk == nil then break end
    local buffer = decoder(chunk)
    while not speaker.playAudio(buffer) do
      os.pullEvent 'speaker_audio_empty'
    end
    audioBuffered = audioBuffered + #buffer
  end
end

-- main
parallel.waitForAll(playVideo, playAudio)
