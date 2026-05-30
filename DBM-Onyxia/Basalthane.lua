local mod	= DBM:NewMod("Basalthane", "DBM-Onyxia")
local L		= mod:GetLocalizedStrings()

mod:SetRevision(("$Revision: 1 $"):sub(12, -3))
mod:SetCreatureID(1114325)

mod:RegisterCombat("combat")
mod:RegisterEvents(
    "SPELL_CAST_START",
	"SPELL_AURA_APPLIED"
)

local warnEruption          = mod:NewTargetAnnounce(2108227, 5)
local warnInfernoTrail	 	= mod:NewCastAnnounce(2108217, 3)
local warnStrike   	        = mod:NewCastAnnounce(2108206, 1)

local specWarnEruptionYou	= mod:NewSpecialWarningYou(2108227, 2)

local timerEruption 	    = mod:NewCastTimer(5, 2108227)
local timerInfernoTrail	    = mod:NewCastTimer(2.5, 2108217)
local timerStrike   	    = mod:NewCastTimer(1, 2108206)

local timerNextEruption     = mod:NewCDTimer(60, 2108227)
local timerNextInfernoTrail = mod:NewCDTimer(14, 2108217)
local timerNextStrike   	= mod:NewCDTimer(15, 2108206)

local timerAuraCrackedArmor = mod:NewBuffActiveTimer(20, 2108234)

function announceEruptionTarget()
    local targetName = nil
    target = mod:GetBossTarget(1114325)
    local selfName = UnitName("player")
    if targetName == selfName then
        specWarnEruptionYou:Show()
        SendChatMessage("Eruption on "..UnitName("player"), "YELL")
    else
        warnEruption:Show(targetName)
    end
end

function mod:SPELL_CAST_START(args)
    if args:IsSpellID(2108227) then
        self:ScheduleMethod(0.4, "announceEruptionTarget")
        timerEruption:Start(args.sourceGUID)
        timerNextEruption:Start()
    elseif args:IsSpellID(2108217) then
        warnInfernoTrail:Show()
        timerInfernoTrail:Start(args.sourceGUID)
        timerNextInfernoTrail:Start()
    elseif args:IsSpellID(2108206) then
        warnStrike:Show()
        timerStrike:Start(args.sourceGUID)
        timerNextStrike:Start()
    end
end

function mod:SPELL_AURA_APPLIED(args)
    if args:IsSpellID(2108234) then
        timerAuraCrackedArmor:Start(args.destName)
    end
end