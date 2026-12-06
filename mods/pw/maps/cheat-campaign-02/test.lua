-- Test: the next mission starts as a private game after a campaign skip.
-- 1. The berry command still works through the new session.

WorldLoaded = function()
    local me = Player.GetPlayer("Multi0")
    local start
    Later(5, function()
        start = me.Cash
        Check(PwTest.SubmitChat("eat berry berry."), "the destination is a private game")
    end)
    Later(16, function()
        Check(me.Cash == start + 10000, "the destination receives its own berry order")
    end)
    FinishWhenDone("CAMPAIGN CHEATS", 25)
end
