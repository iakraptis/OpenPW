-- Test: Berry stock option. The lobby's "Berries per Bush" (PwBerryStock; skirmish and multiplayer) set to 1,000 gives
-- every bush that stock and regrowth cap, whatever the map gives it. The bushes are the berry count test's: three with
-- their own stocks from P01 (1,500, 3,500, 5,000) and one without (the rule's 4,000). With the option at Map Default
-- (the berry count test) they keep their own.
-- 1. Every bush starts with 1,000 berries, and its tooltip shows 1,000.
-- 2. A bush can't be set above 1,000 (the cap regrowth stops at), even one whose own stock is higher.

local function Stock(bush, amount, label)
    local berries = PwTest.Berries(bush)
    local tooltip = PwTest.BerryTooltip(bush)
    Check(berries == amount, label .. " has " .. amount .. " berries (" .. berries .. ")")
    Check(tooltip == "Berries: " .. amount, "the tooltip of " .. label .. " shows " .. amount .. " (" .. tooltip .. ")")
end

WorldLoaded = function()
    Stock(SouthBush, 1000, "the bush of 1,500")
    Stock(EastBush, 1000, "the bush of 3,500")
    Stock(NorthBush, 1000, "the bush of 5,000")
    Stock(AuthoredBush, 1000, "a bush without a stock of its own")

    PwTest.SetBerries(NorthBush, 5000)
    Stock(NorthBush, 1000, "the bush of 5,000 set to 5,000")

    FinishWhenDone("BERRY STOCK", 10)
end
