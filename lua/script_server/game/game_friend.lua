function Game.PlayerBeInviteOtherServer(targetPlayers, fromUserId, content)
  local fromPlatformUserId = content and content.fromUserId or nil
  
  if not fromPlatformUserId then
    return
  end
  for i, player in pairs(targetPlayers) do
    local packet = {
      pid = "OpenOtherServerInvitePlayerTransportUI",
      userId = fromPlatformUserId
    }
    if not player.otherServerContent then
      player.otherServerContent = {}
    end
    player.otherServerContent[fromPlatformUserId] = content
    player:sendPacket(packet)
  end
end
