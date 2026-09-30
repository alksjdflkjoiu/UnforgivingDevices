;   File: UD_DTGate
;   Lets Devious Training levels spare an actor from forced device animations.
;
;   DT mirrors each training stage (0-6) into a faction rank; stage 4 and up is
;   its buff range. Every stage past 3 gives a 25% chance to skip the animation,
;   so a maxed category (stage 6) still gets interrupted a quarter of the time.
;   Without DeviousTraining.esp, or for actors DT does not track, stage reads 0
;   and nothing changes.
Scriptname UD_DTGate Hidden

; DeviousTraining.esp faction FormIDs (rank = training stage). Globals cannot
; read properties, so callers pass these as literals.
;   0x023E6C boots          0x023E6D corset         0x023E6E harness
;   0x023E6F leg cuffs      0x023E70 arm cuffs      0x023E71 gag
;   0x023E72 collar         0x023E73 chastity belt  0x023E74 chastity bra
;   0x023E75 gloves         0x023E76 armbinder/yoke 0x023E77 blindfold
;   0x026988 anal plug      0x026989 vaginal plug   0x0305D9 catsuit
;   0x0305DC hood           0x0305DD pet suit

;/  Function: Stage

    Returns akActor's DT training stage (0-6) for the category whose faction
    has FormID aiFactionID, or 0 when unknown.
/;
Int Function Stage(Actor akActor, Int aiFactionID) Global
    If !akActor || aiFactionID <= 0
        Return 0
    EndIf
    Faction loc_faction = Game.GetFormFromFile(aiFactionID, "DeviousTraining.esp") as Faction
    If !loc_faction
        Return 0
    EndIf
    Int loc_rank = akActor.GetFactionRank(loc_faction)
    If loc_rank < 0
        Return 0
    ElseIf loc_rank > 6
        Return 6
    EndIf
    Return loc_rank
EndFunction

;/  Function: ArousalStage

    Highest stage among the devices that drive arousal animations
    (chastity belt, harness, vaginal and anal plug).
/;
Int Function ArousalStage(Actor akActor) Global
    If Game.GetModByName("DeviousTraining.esp") == 255
        Return 0
    EndIf
    Int loc_res = Stage(akActor, 0x023E73)
    Int loc_s = Stage(akActor, 0x023E6E)
    If loc_s > loc_res
        loc_res = loc_s
    EndIf
    loc_s = Stage(akActor, 0x026989)
    If loc_s > loc_res
        loc_res = loc_s
    EndIf
    loc_s = Stage(akActor, 0x026988)
    If loc_s > loc_res
        loc_res = loc_s
    EndIf
    Return loc_res
EndFunction

;/  Function: SkipChance

    Chance in percent (0-75) that an actor at aiStage avoids the animation.
/;
Int Function SkipChance(Int aiStage) Global
    If aiStage <= 3
        Return 0
    EndIf
    Return (aiStage - 3)*25
EndFunction

;/  Function: RollSkip

    True if an actor at aiStage avoids the animation this time.
/;
Bool Function RollSkip(Int aiStage) Global
    Int loc_chance = SkipChance(aiStage)
    Return loc_chance > 0 && Utility.RandomInt(1, 100) <= loc_chance
EndFunction
