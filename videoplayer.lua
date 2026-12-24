local monitor = peripheral.find 'monitor'
if monitor == nil then error 'No monitor connected' end
if not fs.exists 'video' then error 'No video found' end
monitor.setTextScale(0.5)
for i = 1, #fs.list 'video' do
  monitor.clear()
  local frame = require('video/frame_' .. i - 1)
  for j = 1, #frame.blits do
    monitor.setCursorPos(1, j)
    monitor.blit(frame.blits[j], frame.blits[j], frame.blits[j])
  end
  sleep(0.05)
end
