local handles = T(Player, "PackageHandlers")

function handles:MoveToPos(packet)
  self:setMapPos(self.map, packet.pos)
end
