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
    monitor.setTextScale(0.5)
    local size = { monitor.getSize() }
    local i = 0
    local j = 0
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
