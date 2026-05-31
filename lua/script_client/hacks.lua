function Player:checkAuth(auth, freeList)
    return true
end

function Player:checkAuthRemainingTime(auth)
    return 999999
end

function BuyPhoenix()
    Shop.Buy("myplugin/pet_34", {csv = "config/pet.csv"})
end

print("Hacks loaded: Player:checkAuth overridden, BuyPhoenix defined.")
