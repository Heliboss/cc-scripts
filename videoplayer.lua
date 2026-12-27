-- variables
local dfpwm = require 'cc.audio.dfpwm'
local decoder = dfpwm.make_decoder()
local monitor = peripheral.find 'monitor'
local speaker = peripheral.find 'speaker'
local videoFile = ...
if videoFile == nil then error 'No file argument!' end
if fs.exists(videoFile) then
  Video = io.open(videoFile, 'rb')
  local header = Video:read(59)
  local sig = header:byte(1) * 65536 + header:byte(2) * 256 + header:byte(3)
  if sig ~= 0x627632 then error 'Incompatible file!' end
  Width = header:byte(4) * 256 + header:byte(5)
  Width_2 = Width / 2
  Height = header:byte(6) * 256 + header:byte(7)
  Fps_2 = header:byte(8) / 2
  Colors = {}
  for i = 1, 16 do
    local r = header:byte(6 + i * 3)
    local g = header:byte(7 + i * 3)
    local b = header:byte(8 + i * 3)
    Colors[#Colors + 1] = r * 65536 + g * 256 + b
  end
  Framepairs = header:byte(57) * 65536 + header:byte(58) * 256 + header:byte(59)
  Framesize = Width * Height
  Audio = io.open(videoFile, 'rb')
  Audio:seek('set', 59 + Framepairs * Framesize)
else
  error 'File does not exist!'
end

-- measuring ms per second
local msps = os.epoch()
sleep(1)
msps = os.epoch() - msps

-- lookup table for stringifying hexadecimals
local lut = {}
for i = 0, 255 do
  local hex = '0123456789ABCDEF'
  local high = math.floor(i / 16) + 1
  local low = (i % 16) + 1
  lut[i] = hex:sub(high, high) .. hex:sub(low, low)
end

-- functions
local function applyPalette()
  for i = 1, 16 do
    monitor.setPaletteColor(2 ^ (i - 1), Colors[i])
  end
end

local function decodeDelta(previous, current)
  if previous == nil then return current end
  local decoded = {}
  for i = 1, Framesize do
    decoded[i] = string.char(bit.band(previous:byte(i) + current:byte(i), 0xFF))
  end
  return table.concat(decoded)
end

local function loadFramepair(framepair)
  local frame = {}
  local loaded = {}
  for i = 1, Height * 2 do
    local line = framepair:sub(1 + Width_2 * (i - 1), Width_2 * i)
    local blit = line:gsub('.', function(a) return lut[a:byte()] end)
    frame[#frame + 1] = blit
    if #frame == Height then
      loaded[#loaded + 1] = frame
      frame = {}
    end
  end
  return loaded
end

local function renderFrame(frame)
  for i = 1, #frame do
    monitor.setCursorPos(1, i)
    monitor.blit(frame[i], frame[i], frame[i])
  end
end

local function playVideo()
  applyPalette()
  monitor.setTextScale(0.5)
  local previous
  local start = os.epoch()
  for i = 1, Framepairs do
    local current = Video:read(Framesize)
    local delta = decodeDelta(previous, current)
    previous = delta
    local loaded = loadFramepair(delta)
    for j = 1, 2 do
      renderFrame(loaded[j])
      local expectedFrame = (os.epoch() - start) * Fps_2
      if expectedFrame < i * msps then sleep(0.05) end
    end
  end
end

local function playAudio()
  local chunk = ''
  while chunk ~= nil do
    chunk = Audio:read(1024)
    local buffer = decoder(chunk)
    while not speaker.playAudio(buffer) do
      os.pullEvent 'speaker_audio_empty'
    end
  end
end

-- main
parallel.waitForAll(playVideo, playAudio)
