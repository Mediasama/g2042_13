local handles = Player.PackageHandlers

function Player:getBoxCDWidgetName(boxType, boxIndex)
  return "boxCD_" .. boxType .. "_" .. boxIndex
end

function handles:SyncTimeBox(packet)
  local boxInfo = self:getTimeBoxInfo(packet.type)
  boxInfo[packet.index] = packet.box
  self:updateTimeBoxInfo(packet.type, boxInfo)
  Lib.emitEvent(Event.EVENT_SHOW_TIME_BOX_COUNT_DOWN, packet.type, packet.index, packet.box)
end
