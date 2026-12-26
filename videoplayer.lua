-- variables
local dfpwm = require 'cc.audio.dfpwm'
local decoder = dfpwm.make_decoder()
local monitor = peripheral.find 'monitor'
local speaker = peripheral.find 'speaker'
local videoFile = 'video.blit'
local audioFile = 'audio.dfpwm'
local colorFile = 'palette.color'
if fs.exists(audioFile) then Audio = io.lines(audioFile, 16 * 1024) end
if fs.exists(colorFile) then
  local file = fs.open(colorFile, 'r')
  Width = tonumber(file.readLine())
  Width_2 = Width / 2
  Height = tonumber(file.readLine())
  file.close()
  Colors = io.lines(colorFile)
  if fs.exists(videoFile) then Video = io.lines(videoFile, Width_2) end
end

-- testing how long one second is in Minecraft ms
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
  local i = 1
  for c in Colors do
    if i == 3 then
      monitor.setPaletteColor(colors.white, tonumber('0x' .. c))
    elseif i == 4 then
      monitor.setPaletteColor(colors.orange, tonumber('0x' .. c))
    elseif i == 5 then
      monitor.setPaletteColor(colors.magenta, tonumber('0x' .. c))
    elseif i == 6 then
      monitor.setPaletteColor(colors.lightBlue, tonumber('0x' .. c))
    elseif i == 7 then
      monitor.setPaletteColor(colors.yellow, tonumber('0x' .. c))
    elseif i == 8 then
      monitor.setPaletteColor(colors.lime, tonumber('0x' .. c))
    elseif i == 9 then
      monitor.setPaletteColor(colors.pink, tonumber('0x' .. c))
    elseif i == 10 then
      monitor.setPaletteColor(colors.gray, tonumber('0x' .. c))
    elseif i == 11 then
      monitor.setPaletteColor(colors.lightGray, tonumber('0x' .. c))
    elseif i == 12 then
      monitor.setPaletteColor(colors.cyan, tonumber('0x' .. c))
    elseif i == 13 then
      monitor.setPaletteColor(colors.purple, tonumber('0x' .. c))
    elseif i == 14 then
      monitor.setPaletteColor(colors.blue, tonumber('0x' .. c))
    elseif i == 15 then
      monitor.setPaletteColor(colors.brown, tonumber('0x' .. c))
    elseif i == 16 then
      monitor.setPaletteColor(colors.green, tonumber('0x' .. c))
    elseif i == 17 then
      monitor.setPaletteColor(colors.red, tonumber('0x' .. c))
    elseif i == 18 then
      monitor.setPaletteColor(colors.black, tonumber('0x' .. c))
    end
    i = i + 1
  end
end

local function renderFrame(frame)
  for i = 1, #frame do
    monitor.setCursorPos(1, i)
    monitor.blit(frame[i], frame[i], frame[i])
  end
end

local function playVideo()
  if monitor == nil or Video == nil then return end
  applyPalette()
  monitor.setTextScale(0.5)
  local frame = {}
  local i_byte = 1
  local i_frame = 0
  local start = os.epoch()
  for line in Video do
    local blit = line:gsub('.', function(c) return lut[c:byte()] end)
    i_byte = i_byte + Width_2
    frame[#frame + 1] = blit
    if #frame == Height then
      renderFrame(frame)
      local expectedFrame = (os.epoch() - start) * 20
      if expectedFrame < i_frame * msps then sleep(0.05) end
      i_frame = i_frame + 1
      monitor.clear()
      frame = {}
    end
  end
end

local function playAudio()
  if speaker == nil or Audio == nil then return end
  for chunk in Audio do
    local buffer = decoder(chunk)
    while not speaker.playAudio(buffer) do
      os.pullEvent 'speaker_audio_empty'
    end
  end
end

-- main
parallel.waitForAll(playVideo, playAudio)
