-- variables
local dfpwm = require 'cc.audio.dfpwm'
local decoder = dfpwm.make_decoder()
local monitor = peripheral.find 'monitor'
local speaker = peripheral.find 'speaker'
local video = fs.open('video.blit', 'r')
local audio = 'audio.dfpwm'
if fs.exists(audio) then Samples = io.lines(audio, 16 * 1024) end
local color = 'palette.color'
if fs.exists(color) then Palette = io.lines(color) end

-- testing how long one second is in Minecraft ms
local start = os.epoch()
sleep(1)
local msps = os.epoch() - start

-- functions
local function applyPalette()
  local i = 1
  for c in Palette do
    if i == 1 then
      monitor.setPaletteColor(colors.white, tonumber('0x' .. c))
    elseif i == 2 then
      monitor.setPaletteColor(colors.orange, tonumber('0x' .. c))
    elseif i == 3 then
      monitor.setPaletteColor(colors.magenta, tonumber('0x' .. c))
    elseif i == 4 then
      monitor.setPaletteColor(colors.lightBlue, tonumber('0x' .. c))
    elseif i == 5 then
      monitor.setPaletteColor(colors.yellow, tonumber('0x' .. c))
    elseif i == 6 then
      monitor.setPaletteColor(colors.lime, tonumber('0x' .. c))
    elseif i == 7 then
      monitor.setPaletteColor(colors.pink, tonumber('0x' .. c))
    elseif i == 8 then
      monitor.setPaletteColor(colors.gray, tonumber('0x' .. c))
    elseif i == 9 then
      monitor.setPaletteColor(colors.lightGray, tonumber('0x' .. c))
    elseif i == 10 then
      monitor.setPaletteColor(colors.cyan, tonumber('0x' .. c))
    elseif i == 11 then
      monitor.setPaletteColor(colors.purple, tonumber('0x' .. c))
    elseif i == 12 then
      monitor.setPaletteColor(colors.blue, tonumber('0x' .. c))
    elseif i == 13 then
      monitor.setPaletteColor(colors.brown, tonumber('0x' .. c))
    elseif i == 14 then
      monitor.setPaletteColor(colors.green, tonumber('0x' .. c))
    elseif i == 15 then
      monitor.setPaletteColor(colors.red, tonumber('0x' .. c))
    elseif i == 16 then
      monitor.setPaletteColor(colors.black, tonumber('0x' .. c))
    end
    i = i + 1
  end
end

local function playVideo()
  if monitor == nil or video == nil then
    return
  else
    applyPalette()
    monitor.setTextScale(0.5)
    local size = { monitor.getSize() }
    local i = 0
    local j = 0
    start = os.epoch()
    while true do
      if i == size[2] then
        local expectedFrame = (os.epoch() - start) * 20
        if expectedFrame < j * msps then sleep(0.05) end
        monitor.clear()
        i = 0
        j = j + 1
      end
      local line = video.readLine()
      if line == nil then
        return
      else
        monitor.setCursorPos(1, i + 1)
        monitor.blit(line, line, line)
        i = i + 1
      end
    end
  end
end

local function playAudio()
  if speaker == nil or Samples == nil then
    return
  else
    for chunk in Samples do
      local buffer = decoder(chunk)
      while not speaker.playAudio(buffer) do
        os.pullEvent 'speaker_audio_empty'
      end
    end
  end
end

-- main
parallel.waitForAll(playVideo, playAudio)
