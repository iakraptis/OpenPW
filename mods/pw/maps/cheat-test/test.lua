-- Test: Cheats. The original's single-player cheats, typed in the in-game chat (PwReleaseCheats; PwTest.SubmitChat
-- takes a line as Enter in the chat box does). This is a game with one human player on a local server, as campaign and
-- skirmish games are.
-- 1. "eat berry berry!" is ordinary chat: it isn't taken as a cheat, and gives nothing.
-- 2. "eat berry berry." (the exact phrase, with the period) is taken, and gives the player 10,000 berries.
-- 3. Power needs a selection of the player's own units. With a Chief and a PowerMan selected, only the stronger (the
--    Chief: HP + mana + attack + armour) is raised to max level and gains health, mana, attack and armour. Repeating
--    adds the bonuses again.
-- 4. Reveal makes distant cells visible. Using it again restores fog and keeps the cells explored.
-- 5. Campaign commands are rejected on this non-campaign map. Check the story and destination
--    routing for skips, the ending, and all twelve jumps in an installed campaign.

WorldLoaded = function()
    local me = Player.GetPlayer("Multi0")
    local far = CPos.New(17, 2)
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

    Later(12, function()
        Check(not PwTest.SubmitChat("i got a power."), "power requires a selection")
        PwTest.Select(NeutralFighter)
        Check(not PwTest.SubmitChat("i got a power."), "power ignores other players' units")
        Check(PwTest.ShroudStatus(me, far) == "shrouded", "the distant cell starts shrouded")
        Check(not PwTest.SubmitChat("where am i?"), "reveal requires the space before the question mark")
    end)

    Later(16, function()
        Check(PwTest.ShroudStatus(me, far) == "shrouded", "the ordinary chat leaves shroud unchanged")
        Check(PwTest.SubmitChat("where am i ?"), "the exact reveal command is taken")
        WaitFor("reveal gives sight at a distant cell", 35,
            function() return PwTest.ShroudStatus(me, far) == "visible" end, function(ok)
                if ok then
                    Check(PwTest.SubmitChat("where am i ?"), "the reveal command can be toggled")
                    WaitFor("the second use keeps exploration but restores fog", 20,
                        function() return PwTest.ShroudStatus(me, far) == "explored" end)
                end
            end)
    end)

    Later(20, function()
        Chief.Health = Chief.Health - 10
        PwTest.SetMana(Chief, 5)
        PwTest.SelectAll({ Fighter, Chief })
        local level = PwTest.Rule(Chief.Type, "PwLevels", "MaxLevel")
        local maxHp = Chief.MaxHealth
        local hp = Chief.Health
        local maxMana = PwTest.MaxMana(Chief)
        local mana = PwTest.Mana(Chief)
        local attack = PwTest.AttackBonus(Chief)
        local armor = PwTest.ArmorBonus(Chief)
        local otherLevel = PwTest.Level(Fighter)
        local otherMaxHp = Fighter.MaxHealth

        Check(not PwTest.SubmitChat("I got a power."), "power is case-sensitive")
        Check(not PwTest.SubmitChat("i got power."), "power requires the exact phrase")
        Check(PwTest.SubmitChat("i got a power."), "the exact power command is taken")
        WaitFor("power raises the strongest selected unit's max HP", 20, function() return Chief.MaxHealth == maxHp + 100 end, function(ok)
            if not ok then return end
            Check(PwTest.Level(Chief) == level, "the strongest selected unit reaches the maximum level")
            Check(Chief.Health == hp + 100, "power adds 100 current HP even when wounded")
            Check(PwTest.MaxMana(Chief) == maxMana + 100 and PwTest.Mana(Chief) == mana + 100,
                "power adds 100 maximum and current mana")
            Check(PwTest.AttackBonus(Chief) == attack + 100, "power adds exactly 100 attack including level bonuses")
            Check(PwTest.ArmorBonus(Chief) == armor + 100, "power adds exactly 100 armour including level bonuses")
            Check(PwTest.Level(Fighter) == otherLevel and Fighter.MaxHealth == otherMaxHp, "the other selected unit is unaffected")
            Check(PwTest.SubmitChat("i got a power."), "power can be used again on a maximum-level unit")
            WaitFor("each use adds another 100 max HP", 20, function() return Chief.MaxHealth == maxHp + 200 end)
        end)
    end)

    Later(24, function()
        Check(not PwTest.SubmitChat("skip the scenario."), "skip is campaign-only")
        Check(not PwTest.SubmitChat("show ending story."), "ending is campaign-only")
        Check(PwTest.CampaignCheatRoute("primitive-01", "skip the scenario.") == "primitive-01/primitive-02",
            "skip tells the current mission's ending before the next mission")
        Check(PwTest.CampaignCheatRoute("primitive-12", "skip the scenario.") == "primitive-12/",
            "skipping the final stage ends the campaign")
        Check(PwTest.CampaignCheatRoute("primitive-01", "show ending story.") == "primitive-12/",
            "the ending command chooses the race's final story and ends the campaign")
        for n = 1, 12 do
            local phrase = "go stage #" .. n
            local story = n == 1 and "" or string.format("primitive-%02d", n - 1)
            local destination = string.format("primitive-%02d", n)
            Check(not PwTest.SubmitChat(phrase), phrase .. " is campaign-only")
            Check(PwTest.CampaignCheatRoute("primitive-01", phrase) == story .. "/" .. destination,
                phrase .. " routes to that mission using the preceding story")
        end
        for _, phrase in ipairs({ "skip scenario.", "show ending story", "go stage #0", "go stage #01", "go stage #13", "go stage #2." }) do
            Check(PwTest.CampaignCheatRoute("primitive-01", phrase) == "", phrase .. " is ordinary chat")
        end
    end)

    FinishWhenDone("CHEATS", 85)
end
