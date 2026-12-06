-- Selection commands and selected-unit stats in the English in-game panel.
-- Check the grid and existing commands across all four races; show health and caster mana only where applicable.
-- Exercise all ten Guard/Hold registrations, split selections, auto-targeting, and stale selection during input.

local guard, hold = 3, 4
local units
local function Select(actor)
    PwTest.Select(actor)
    PwTest.RefreshSelectionPanels()
end

local function Cell(index, text)
    local actual = PwTest.CommandCell(index)
    Check(actual:sub(1, #text) == text and (text ~= "" or actual == ""),
        "cell " .. index .. " shows " .. (text == "" and "nothing" or text) .. " (got " .. actual .. ")")
end

local function Click(index)
    Check(PwTest.ClickCommandCell(index), "click command in cell " .. index)
end

local function HasStat(text)
    return string.find(PwTest.SelectionStats(), text, 1, true) ~= nil
end

local function CheckGrid(actor, positionCommands, ability)
    Select(actor)
    Cell(0, "Attack")
    Cell(1, "Hunt")
    Cell(2, "Patrol")
    Cell(guard, positionCommands and "Guard" or "")
    Cell(hold, positionCommands and "Hold Position" or "")
    if positionCommands then
        Check(PwTest.PositionControlsAligned(), actor.Type .. " position controls align with the command grid")
    end
    Cell(5, ability or "")
end

local function CheckBuildChoices(count)
    local actual = 0
    for i = 5, 15 do
        if i ~= 8 and i ~= 9 and PwTest.CommandCell(i) ~= "" then actual = actual + 1 end
    end
    Check(actual == count, "build category shows " .. count .. " choices (got " .. actual .. ")")
end

local function CheckManaSpend()
    Select(WhiteElf)
    Click(5)
    Check(PwTest.InputMode() == "AbilityOrderGenerator", "Shield enters ability targeting")
    local mana = PwTest.Mana(WhiteElf)
    PwTest.CastOn(WhiteElf, "shield", RedElf)
    WaitFor("Shield spends displayed mana", 100, function()
        return PwTest.Shield(RedElf) > 0
    end, function()
        PwTest.RefreshSelectionPanels()
        Check(PwTest.Mana(WhiteElf) < mana and HasStat("Mana " .. PwTest.Mana(WhiteElf) .. "/" .. PwTest.MaxMana(WhiteElf)),
            "mana caption updates after casting Shield")
    end)
end

local function Presentation()
    Player.GetPlayer("Multi0").Cash = 5000
    CheckGrid(Chief, true, "Locked: Fall out")
    local full = PwTest.SelectionHealthWidth()
    Check(full > 0 and HasStat("HP " .. Chief.Health .. "/" .. Chief.MaxHealth), "Chief displays full health")
    Chief.Health = math.floor(Chief.MaxHealth / 2)
    PwTest.RefreshSelectionPanels()
    local damaged = PwTest.SelectionHealthWidth()
    Check(damaged > 0 and damaged < full and HasStat("HP " .. Chief.Health .. "/" .. Chief.MaxHealth),
        "health fill and caption update together after damage")
    Check(HasStat("Mana " .. PwTest.Mana(Chief) .. "/" .. PwTest.MaxMana(Chief)), "Chief displays mana")

    CheckGrid(RedElf, true, "Locked: Thunder bolt")
    PwTest.GiveLevels(RedElf, 1)
    PwTest.RefreshSelectionPanels()
    Cell(5, "Thunder bolt")
    CheckGrid(WhiteElf, true, "Locked: Shield")
    Cell(6, "Locked: Mass temper")
    PwTest.GiveLevels(WhiteElf, 1)
    PwTest.RefreshSelectionPanels()
    Cell(5, "Shield")
    Cell(6, "Locked: Mass temper")
    CheckGrid(Velocis, false, "Locked: Disguise")
    Check(not HasStat("Mana "), "Tyrano units without mana show no mana")
    CheckGrid(Dilophos, true, "Locked: Disguise")
    CheckGrid(Skeleton, true)
    Check(HasStat("KP ") and not HasStat("Mana "), "Skeleton shows kill points without mana")
    Select(ZeroMana)
    Check(PwTest.MaxMana(ZeroMana) == 0 and not HasStat("Mana "), "zero-capacity mana stays hidden")

    CheckGrid(Buildman, true)
    Cell(8, "Base buildings")
    Cell(9, "War buildings")
    CheckBuildChoices(0)
    Click(8)
    PwTest.RefreshSelectionPanels()
    CheckBuildChoices(2)
    Click(5)
    Check(PwTest.InputMode() == "BuildAtCellOrderGenerator", "available building enters placement mode")
    Click(9)
    PwTest.RefreshSelectionPanels()
    CheckBuildChoices(8)
    Click(9)
    PwTest.RefreshSelectionPanels()
    CheckBuildChoices(0)

    PwTest.SetMeat(Powerman, 1)
    PwTest.SelectAll({ Buildman, Powerman, Chief, Revolver })
    PwTest.RefreshSelectionPanels()
    Click(9)
    PwTest.RefreshSelectionPanels()
    Cell(2, "Locked: Unload")
    Cell(15, "Share meat")
    CheckBuildChoices(9) -- Count the eight buildings and the Share meat button.
    PwTest.SetMeat(Powerman, 0)

    Select(Sanctuary)
    Cell(guard, "Improve Gathering Amount")
    Cell(hold, "Improve StoneTower Detection")
    Cell(0, "BuildMan")
    local queued = PwTest.QueueLength(Sanctuary)
    Click(0)
    WaitFor("training still uses the production queue", 45, function()
        return PwTest.QueueLength(Sanctuary) > queued
    end)
end

-- Hotkeys always go through the stock ingame ControlGroups widget.
local function GroupKey(action, number)
    Check(PwTest.PressHotkey(string.format("ControlGroup%s%02d", action, number)),
        action .. " control group " .. number .. " through the keyboard")
end

local function Recall(number, actors)
    GroupKey("Select", number)
    Check(PwTest.SelectedExactly(actors), "group " .. number .. " recalls exactly the expected actors")
end

local function Portrait(caption, actor)
    Check(PwTest.ClickPortrait(caption), "click visible " .. caption .. " portrait")
    Check(PwTest.SelectedExactly({ actor }), caption .. " portrait selects the intended actor alone")
    PwTest.RefreshSelectionPanels()
end

local function LevelReselect()
    PwTest.GiveExperience(WhiteElf, 3)
    PwTest.SetMana(WhiteElf, PwTest.MaxMana(WhiteElf) - 7)
    PwTest.Select(LowRedElf)
    PwTest.AddToSelection(WhiteElf)
    GroupKey("Create", 6)
    Select(Sanctuary)
    Recall(6, { LowRedElf, WhiteElf })
    PwTest.RefreshSelectionPanels()
    Cell(5, "")
    Portrait("RedElf", LowRedElf)
    Check(HasStat("Level 1 (0/") and HasStat("Mana " .. PwTest.Mana(LowRedElf) .. "/" .. PwTest.MaxMana(LowRedElf)),
        "R4 low caster shows its own level, XP and mana after portrait reselection")
    Cell(5, "Locked: Thunder bolt")
    Check(PwTest.CommandDescription(5) == "Needs level 2.", "R4 locked Thunder bolt shows the full displayed level requirement")
    PwTest.GiveLevels(LowRedElf, 1)
    PwTest.RefreshSelectionPanels()
    Check(PwTest.Level(LowRedElf) == 1, "R4 spell unlock threshold is still internal level 1")
    Cell(5, "Thunder bolt")
    Click(5)
    Check(PwTest.InputMode() == "AbilityOrderGenerator", "R4 unlocked Thunder bolt accepts targeting")

    Recall(6, { LowRedElf, WhiteElf })
    PwTest.RefreshSelectionPanels()
    Portrait("WhiteElf", WhiteElf)
    Check(HasStat("Level 2 (3/") and HasStat("Mana " .. PwTest.Mana(WhiteElf) .. "/" .. PwTest.MaxMana(WhiteElf)),
        "R4 leveled caster shows its own overflowing XP and mana")
    Cell(5, "Shield")
    Click(5)
    Check(PwTest.InputMode() == "AbilityOrderGenerator", "R4 reselected WhiteElf accepts Shield targeting")
    PwTest.GiveExperience(WhiteElf, 100000)
    Recall(6, { LowRedElf, WhiteElf })
    PwTest.RefreshSelectionPanels()
    Portrait("WhiteElf", WhiteElf)
    Check(PwTest.Experience(WhiteElf) == 0 and HasStat("Level 10 (0/"),
        "R4 capped actor still displays Level 10 and zero XP after recall and reselection")
end

local function CargoRecall()
    PwTest.Select(Powerman)
    PwTest.AddToSelection(Revolver)
    GroupKey("Create", 5)
    Powerman.EnterTransport(Revolver)
    WaitFor("R3 group passenger loads through the transport activity", 160, function()
        return Revolver.HasPassengers and not Powerman.IsInWorld
    end, function(ok)
        if not ok then return end
        Select(Sanctuary)
        Recall(5, { Revolver })
        PwTest.RefreshSelectionPanels()
        Cell(hold, "")
        Cell(5, "Unload")
        Click(5)
        Check(PwTest.InputMode() == "UnloadAtOrderGenerator", "R2 loaded transport accepts Unload targeting")
        Recall(2, { RedElf })
        Check(PwTest.InputMode() == "PwUnitOrderGenerator" and Revolver.HasPassengers,
            "R2 recall cancels the previous transport's Unload targeting")
        Recall(5, { Revolver })
        PwTest.RefreshSelectionPanels()
        Click(5)
        Check(PwTest.ConfirmTarget(Revolver.Location, "PwUnloadAt", { Revolver }),
            "R2 confirming Unload issues to the current transport only")
        WaitFor("R3 cargo unloads back into the world", 160, function()
            return Powerman.IsInWorld and not Revolver.HasPassengers
        end, function(unloaded)
            if not unloaded then return end
            Recall(5, { Powerman, Revolver })
            PwTest.RefreshSelectionPanels()
            Cell(hold, "Hold Position")
            LevelReselect()
        end)
    end)
end

local function LifetimeRecall()
    PwTest.Select(Devil)
    PwTest.AddToSelection(Masos)
    GroupKey("Create", 4)
    local enemy = Player.GetPlayer("Enemy")
    Masos.Owner = enemy
    PwTest.AfterFrameEnd(Expect("R3 transfer before stock group cleanup", function()
        Check(Masos.Owner == enemy and Masos.IsInWorld, "R3 former group member is now a live foreign fighter")
        Recall(4, { Devil })
        PwTest.RefreshSelectionPanels()
        Click(0)
        PwTest.SelectAll({ Devil, Masos })
        Check(PwTest.ConfirmTarget(Devil.Location + CVec.New(2, 0), "AttackMove", { Devil }),
            "R2 Attack Move callback filters a foreign fighter even in raw selection")
        Recall(4, { Devil })
        PwTest.RefreshSelectionPanels()
        Check(PwTest.HoldHighlighted() == PwTest.Holding(Devil), "R3 highlight follows the single valid survivor")
        Later(3, function()
            Recall(4, { Devil })
            PwTest.RefreshSelectionPanels()
            Click(0)
            PwTest.DisposeActor(Devil)
            PwTest.AfterFrameEnd(Expect("R3 disposal before stock group cleanup", function()
                Check(not Devil.IsInWorld, "R3 the last member is disposed")
                Recall(4, {})
                Check(PwTest.InputMode() == "PwUnitOrderGenerator" and not PwTest.HoldHighlighted(),
                    "R3 fully stale recall clears attack targeting and Hold highlight")
                PwTest.RefreshSelectionPanels()
                Cell(guard, "")
                Cell(hold, "")
                Check(PwTest.SelectionHealthWidth() == 0, "R3 fully stale replacement leaves the panel empty")
                Later(3, function()
                    Recall(4, {})
                    PwTest.RefreshSelectionPanels()
                    Cell(hold, "")
                    CargoRecall()
                end)
            end))
        end)
    end))
end

local function HeldRecall(mixed, savedStance)
    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Check(PwTest.Holding(Powerman) and not PwTest.Holding(Buildman) and not PwTest.HoldHighlighted(),
        "R3 Hold persists across recall and mixed held/unheld members do not highlight")
    Click(hold)
    WaitFor("R3 Hold reaches all eligible recalled members", 50, function()
        return PwTest.Holding(Buildman) and PwTest.Holding(Chief) and PwTest.Holding(Powerman)
    end, function()
        Check(PwTest.HoldHighlighted() and not PwTest.Holding(Revolver),
            "R3 unsupported Revolver does not participate in Hold highlight")
        Select(Sanctuary)
        Recall(1, mixed)
        PwTest.RefreshSelectionPanels()
        Check(PwTest.HoldHighlighted(), "R3 all-held highlight returns on recall")
        Click(guard)
        WaitFor("R3 Guard releases all eligible recalled members", 50, function()
            return not PwTest.Holding(Buildman) and not PwTest.Holding(Chief) and not PwTest.Holding(Powerman)
        end, function()
            Check(PwTest.Stance(Powerman) == savedStance and not PwTest.HoldHighlighted(),
                "R3 Guard restores saved stance and clears the recalled highlight")
            LifetimeRecall()
        end)
    end)
end

local function SameFrameRecall(mixed, savedStance)
    Select(RedElf)
    GroupKey("Create", 2)
    Select(Sanctuary)
    GroupKey("Create", 9)
    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Click(0)
    local attackMode = "PwAttackMoveOrderGenerator"
    Check(PwTest.PressCommandCell(guard), "R2 press Guard on group A before recall")
    Recall(2, { RedElf })
    PwTest.ReleasePanelButton()
    Click(hold)
    Click(guard)
    Click(2)
    Check(PwTest.PressHotkey("Patrol"), "R2 press the cached Patrol shortcut before panel refresh")
    Check(PwTest.ClickPortrait("PowerMan"), "R2 click the cached PowerMan portrait before panel refresh")
    Check(PwTest.SelectedExactly({ RedElf }) and PwTest.InputMode() == attackMode,
        "R2 stale buttons, hotkey and portrait preserve group B and its retargeted Attack Move mode")

    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Click(0)
    Check(PwTest.PressCommandCell(hold), "R2 press Hold on group A before recall and panel refresh")
    Recall(2, { RedElf })
    PwTest.RefreshSelectionPanels()
    PwTest.ReleasePanelButton()
    Check(PwTest.InputMode() == attackMode, "R2 release after refresh cannot click the replacement Hold button")
    Check(PwTest.ConfirmTarget(RedElf.Location + CVec.New(1, 0), "AttackMove", { RedElf }),
        "R2 Attack Move retargets to exactly the recalled attacker")

    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Click(0)
    Recall(9, { Sanctuary })
    Check(PwTest.InputMode() == "PwUnitOrderGenerator", "R2 Attack Move cancels on recall with no attacker")
    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Click(2)
    Check(PwTest.InputMode() == "PatrolOrderGenerator", "R2 Patrol targets from group A")
    Recall(2, { RedElf })
    Check(PwTest.InputMode() == "PwUnitOrderGenerator", "R2 Patrol cancels on recall")

    PwTest.SetMana(WhiteElf, PwTest.MaxMana(WhiteElf))
    Select(WhiteElf)
    Click(5)
    Check(PwTest.InputMode() == "AbilityOrderGenerator", "R2 Shield targets from its caster")
    Recall(2, { RedElf })
    Click(5)
    Check(PwTest.InputMode() == "PwUnitOrderGenerator", "R2 recall cancels Shield and its stale button cannot restart it")
    Select(Buildman)
    Click(8)
    PwTest.RefreshSelectionPanels()
    Click(5)
    Check(PwTest.InputMode() == "BuildAtCellOrderGenerator", "R2 BuildMan starts placement")
    Recall(2, { RedElf })
    Check(PwTest.InputMode() == "PwUnitOrderGenerator", "R2 recall cancels placement by the old builder")
    PwTest.RefreshSelectionPanels()
    Later(5, function()
        Check(PwTest.Holding(Powerman) and not PwTest.Holding(Buildman) and not PwTest.Holding(Chief) and
            not PwTest.Holding(RedElf), "R2 both stale clicks and deferred releases leave old and new actors unchanged")
        Click(hold)
        WaitFor("R2 refreshed Hold reaches group B", 50, function() return PwTest.Holding(RedElf) end, function()
            Check(PwTest.Holding(Powerman) and not PwTest.Holding(Buildman) and not PwTest.Holding(Chief),
                "R2 refreshed Hold leaves former group A members unchanged")
            Click(guard)
            WaitFor("R2 refreshed Guard reaches group B", 50, function() return not PwTest.Holding(RedElf) end, function()
                Check(PwTest.Holding(Powerman), "R2 refreshed Guard leaves the former held actor alone")
                HeldRecall(mixed, savedStance)
            end)
        end)
    end)
end

local function GroupRegressions()
    local mixed = { Buildman, Powerman, Chief, Revolver }
    PwTest.Select(Buildman)
    for i = 2, #mixed do PwTest.AddToSelection(mixed[i]) end
    Check(PwTest.SelectedExactly(mixed), "R1 additive setup selects the heterogeneous group")
    GroupKey("Create", 1)
    PwTest.SetMeat(Powerman, 1)
    Select(Sanctuary)
    Cell(0, "BuildMan")
    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Cell(0, "Attack")
    Cell(1, "Hunt")
    Cell(2, "Patrol")
    Cell(guard, "Guard")
    Cell(hold, "Hold Position")
    Cell(5, "Share meat")
    Cell(6, "Locked: Unload")
    Cell(7, "")
    Cell(8, "Base buildings")
    Cell(9, "War buildings")
    Check(PwTest.PositionControlsAligned(), "R1 mixed group preserves reserved command cells")
    Portrait("BuildMan", Buildman)
    Cell(5, "")
    Click(8)
    PwTest.RefreshSelectionPanels()
    CheckBuildChoices(2)
    Check(PwTest.PressCommandCell(5), "R1 press BuildMan construction choice before changing builders")
    PwTest.AddToSelection(Wizard)
    PwTest.AddToSelection(Powerman)
    PwTest.AddToSelection(Revolver)
    GroupKey("Create", 7)
    Select(Sanctuary)
    Recall(7, { Buildman, Wizard, Powerman, Revolver })
    PwTest.RefreshSelectionPanels()
    PwTest.ReleasePanelButton()
    Check(PwTest.InputMode() == "PwUnitOrderGenerator", "R1 former builder click cannot start placement after recall")
    Portrait("Wizard", Wizard)
    Check(PwTest.CommandCell(5):find("Heaven", 1, true) ~= nil, "R1 second builder displays the distinct Elf palette")
    Check(PwTest.CommandCell(8) ~= "Base buildings" and PwTest.CommandCell(9) ~= "War buildings",
        "R1 second builder clears the old category bindings")
    -- Assigning group 7 moved its actors out of group 1. Restore the original mix.
    PwTest.Select(Buildman)
    for i = 2, #mixed do PwTest.AddToSelection(mixed[i]) end
    GroupKey("Create", 1)
    Select(Sanctuary)
    Recall(1, mixed)
    PwTest.RefreshSelectionPanels()
    Portrait("BuildMan", Buildman)
    CheckBuildChoices(0)
    Cell(8, "Base buildings")
    Select(Powerman)
    local savedStance = PwTest.Stance(Powerman)
    Click(hold)
    WaitFor("R3 seed one held member in the mixed group", 50, function() return PwTest.Holding(Powerman) end, function()
        SameFrameRecall(mixed, savedStance)
    end)
end

local function StaleSelection()
    Select(Zombie)
    Click(hold)
    WaitFor("Zombie enters Hold before disposal", 50, function()
        return PwTest.Holding(Zombie)
    end, function()
        Check(PwTest.HoldHighlighted(), "Hold highlights for living Zombie")
        Click(0)
        local mode = PwTest.InputMode()
        Check(mode == "PwAttackMoveOrderGenerator", "Zombie has pending Attack targeting")
        PwTest.DisposeActor(Zombie)
        PwTest.AfterFrameEnd(Expect("disposed selection checked before panel tick", function()
            Check(not Zombie.IsInWorld and not PwTest.HoldHighlighted(), "disposed Zombie clears cached Hold highlight")
            Click(hold)
            Click(guard)
            Check(PwTest.InputMode() == mode, "stale-only position clicks leave map targeting active")
            PwTest.RefreshSelectionPanels()
            Cell(hold, "")
            Check(PwTest.SelectionHealthWidth() == 0, "selection clears after Zombie disposal")
            GroupRegressions()
        end))
    end)
end

local function TransferredSelection()
    Select(Devil)
    Click(hold)
    WaitFor("Devil enters Hold before ownership change", 50, function()
        return PwTest.Holding(Devil)
    end, function()
        PwTest.SelectAll({ Devil, Skeleton })
        PwTest.RefreshSelectionPanels()
        Check(not PwTest.HoldHighlighted(), "the non-holding Skeleton prevents the mixed highlight")
        local enemy = Player.GetPlayer("Enemy")
        Skeleton.Owner = enemy
        PwTest.AfterFrameEnd(Expect("transferred selection checked before panel tick", function()
            Check(Skeleton.IsInWorld and Skeleton.Owner == enemy, "Skeleton changes owner while selected")
            Check(PwTest.HoldHighlighted(), "cached Hold highlight considers only the remaining local actor")
            PwTest.MoveOrder(Devil, Devil.Location + CVec.New(1, 0))
            Check(not PwTest.Holding(Devil), "Move releases the remaining local actor")
            Click(hold)
            WaitFor("mixed stale selection still reaches the local actor", 50, function()
                return PwTest.Holding(Devil)
            end, function()
                Check(not PwTest.Holding(Skeleton), "Hold skips the transferred Skeleton")
                StaleSelection()
            end)
        end))
    end)
end

local function GuardCombat(fighter)
    local start = fighter.CenterPosition
    local enemyCell = fighter.Location + CVec.New(4, 0)
    local target = Actor.Create("guard-target", true, { Owner = Player.GetPlayer("Enemy"), Location = enemyCell })
    WaitFor("guarding fighter pursues and kills a hostile outside melee range", 260, function()
        return target.IsDead
    end, function()
        Later(10, function()
            local combatPosition = fighter.CenterPosition
            Check(combatPosition ~= start, "Guard allows pursuit away from the stopping position")
            Later(20, function()
                Check(fighter.IsIdle and fighter.CenterPosition == combatPosition,
                    "after target loss Guard stays at the combat position")
                TransferredSelection()
            end)
        end)
    end)
end

local function CheckGuard(stances)
    Click(guard)
    WaitFor("Guard releases every held unit", 50, function()
        for _, unit in ipairs(units) do
            if PwTest.Holding(unit) then return false end
        end
        return true
    end, function()
        for i, unit in ipairs(units) do
            Check(PwTest.Stance(unit) == stances[i], unit.Type .. " restores its original stance")
        end
        Check(PwTest.Hunting(Powerman), "Hold and Guard preserve the Hunt toggle")
        Later(10, function()
            local halted = Powerman.CenterPosition
            Later(12, function()
                Check(Powerman.IsIdle and Powerman.CenterPosition == halted, "Guard interrupts ordinary movement")
                GuardCombat(Powerman)
            end)
        end)
    end)
end

local function CheckHold(stances)
    local stopped = {}
    for i, unit in ipairs(units) do stopped[i] = unit.CenterPosition end
    Later(12, function()
        for i, unit in ipairs(units) do
            Check(unit.CenterPosition == stopped[i], unit.Type .. " stays in place on Hold")
        end
        PwTest.MoveOrder(Powerman, Powerman.Location + CVec.New(8, 0))
        Check(not PwTest.Holding(Powerman) and PwTest.Holding(Buildman),
            "move releases Hold on its subject only")
        Check(not PwTest.HoldHighlighted(), "mixed Hold selection does not highlight")
        Later(6, function() CheckGuard(stances) end)
    end)
end

local function PositionOrders()
    PwTest.SelectAll(units)
    PwTest.RefreshSelectionPanels()
    local stances, origin = {}, {}
    for i, unit in ipairs(units) do
        stances[i] = PwTest.Stance(unit)
        origin[i] = unit.CenterPosition
        PwTest.MoveOrder(unit, unit.Location + CVec.New(9, 0))
    end
    WaitFor("all registered units begin moving", 80, function()
        for i, unit in ipairs(units) do
            if unit.CenterPosition == origin[i] then return false end
        end
        return true
    end, function()
        Click(hold)
        WaitFor("Hold reaches all ten registered actor types", 50, function()
            for _, unit in ipairs(units) do
                if not PwTest.Holding(unit) then return false end
            end
            return true
        end, function()
            Check(PwTest.HoldHighlighted(), "Hold highlights when every eligible unit holds")
            for _, unit in ipairs(units) do
                Check(PwTest.Stance(unit) == "Defend", unit.Type .. " switches to stationary targeting")
            end
            Later(10, function() CheckHold(stances) end)
        end)
    end)
end

WorldLoaded = function()
    units = { Buildman, Powerman, Chief, RedElf, WhiteElf, Masos, Dilophos, Skeleton, Devil, Zombie }
    Later(3, Presentation)
    Later(8, CheckManaSpend)
    Later(115, function()
        Select(Powerman)
        Check(not HasStat("Mana "), "ordinary fighter has no mana caption")
        Click(0)
        Check(PwTest.InputMode() == "PwAttackMoveOrderGenerator", "Attack still targets the map")
        Click(2)
        Check(PwTest.InputMode() == "PatrolOrderGenerator", "Patrol still targets the map")
        Click(guard)
        Check(PwTest.InputMode() ~= "PatrolOrderGenerator", "Guard clears pending Patrol targeting")
        Click(1)
        WaitFor("Hunt still toggles through the command grid", 50, function()
            return PwTest.Hunting(Powerman)
        end, PositionOrders)
    end)
    FinishWhenDone("SELECTION COMMANDS", 1400)
end