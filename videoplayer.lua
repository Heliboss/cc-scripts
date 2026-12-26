-- variables
local dfpwm = require 'cc.audio.dfpwm'
local decoder = dfpwm.make_decoder()
local monitor = peripheral.find 'monitor'
local speaker = peripheral.find 'speaker'
local videoFile = ...
if videoFile == nil then error 'No file argument!' end
if fs.exists(videoFile) then
  Video = io.open(videoFile, 'rb')
  local header = Video:read(55)
  local sig = header:byte(1) * 256 + header:byte(2)
  if sig ~= 0x63dd then error 'Incompatible file!' end
  Width = header:byte(3)
  Width_2 = Width / 2
  Height = header:byte(4)
  Colors = {}
  for i = 1, 16 do
    local r = header:byte(2 + i * 3)
    local g = header:byte(3 + i * 3)
    local b = header:byte(4 + i * 3)
    Colors[#Colors + 1] = r * 65536 + g * 256 + b
  end
  Framepairs = header:byte(53) * 65536 + header:byte(54) * 256 + header:byte(55)
  Framesize = Width * Height
  Audio = io.open(videoFile, 'rb')
  Audio:seek('set', 55 + Framepairs * Framesize)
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
  local start = os.epoch()
  for i = 1, Framepairs do
    local framepair = Video:read(Framesize)
    local loaded = loadFramepair(framepair)
    for j = 1, 2 do
      renderFrame(loaded[j])
      local expectedFrame = (os.epoch() - start) * 10
      if expectedFrame < i * msps then sleep(0.05) end
    end
  end
end

local function playAudio()
  repeat
    local chunk = Audio:read(1024)
    local buffer = decoder(chunk)
    while not speaker.playAudio(buffer) do
      os.pullEvent 'speaker_audio_empty'
    end
  until chunk == nil
end

-- main
parallel.waitForAll(playVideo, playAudio)
