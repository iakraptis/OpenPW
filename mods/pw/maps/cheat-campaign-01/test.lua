-- Test: the campaign skip cheat starts another private game in the next stage.
-- 1. A stage with no installed map is rejected.
-- 2. The exact skip command is taken. The destination map reports the result.

WorldLoaded = function()
    Later(5, function()
        local unavailable = not PwTest.SubmitChat("go stage #12")
        Check(unavailable, "a jump to an unavailable stage is rejected")
        if not unavailable then
            Finish()
            return
        end

        local accepted = PwTest.SubmitChat("skip the scenario.")
        Check(accepted, "skip is accepted in a private campaign")
        if not accepted then
            Finish()
        end
    end)
    Later(80, function()
        Check(false, "skip should leave this map and start the next mission")
    end)
    FinishWhenDone("CAMPAIGN CHEATS", 85)
end
