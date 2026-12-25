-- variables
local dfpwm = require 'cc.audio.dfpwm'
local decoder = dfpwm.make_decoder()
local monitor = peripheral.find 'monitor'
local speaker = peripheral.find 'speaker'
local video = fs.open('video.blit', 'r')
local audio = 'audio.dfpwm'
if fs.exists(audio) then Samples = io.lines(audio, 16 * 1024) end

-- testing how long one second is in Minecraft ms
local test = os.epoch()
sleep(1)
local msps = os.epoch() - test

-- functions
local function playVideo()
  if monitor == nil or video == nil then
    return
  else
    start = os.epoch()
    local i = 0
    while true do
      monitor.setTextScale(0.5)
      local size = { monitor.getSize() }
      if i % size[2] == 0 then
        local expectedFrame = (os.epoch() - start) / msps * 1000 / 50
        if expectedFrame < i / size[2] then sleep(0.05) end
        monitor.clear()
      end
      local line = video.readLine()
      if line == nil then
        return
      else
        monitor.setCursorPos(1, i % size[2] + 1)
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
