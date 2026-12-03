-- Test: Cheats. The original's single-player cheats, typed in the in-game chat (PwReleaseCheats; PwTest.SubmitChat
-- takes a line as Enter in the chat box does). This is a game with one human player on a local server, as campaign and
-- skirmish games are.
-- 1. "eat berry berry!" is ordinary chat: it isn't taken as a cheat, and gives nothing.
-- 2. "eat berry berry." (the exact phrase, with the period) is taken, and gives the player 10,000 berries.

WorldLoaded = function()
    local me = Player.GetPlayer("Multi0")
    local start
    Later(1, function()
        start = me.Cash
        Check(not PwTest.SubmitChat("eat berry berry!"), "\"eat berry berry!\" is ordinary chat, not the cheat")
    end)

    Later(5, function()
        Check(me.Cash == start, "ordinary chat gives no berries (" .. (me.Cash - start) .. ")")
        Check(PwTest.SubmitChat("eat berry berry."), "\"eat berry berry.\" is taken as the cheat")
    end)

    Later(10, function()
        Check(me.Cash == start + 10000, "the cheat gives 10,000 berries (" .. (me.Cash - start) .. ")")
    end)

    FinishWhenDone("CHEATS", 20)
end
