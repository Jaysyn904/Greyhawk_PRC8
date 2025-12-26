// Implements the collapse of the Ghost Pile of Inverness into the Deep Pit.
// Since this is longish and there are two ways this could be called, I thought
// collecting this into its own script was a good idea.
// This gets executed by the pile of rubble.


// Creates rock explosions and other fun stuff.
void DoCollapseEffects(location lTarget);


void main()
{
    object oRubble = OBJECT_SELF;

    // Shake and rumble.
    PlaySound("as_na_rockfalgl1");
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SCREEN_SHAKE), oRubble);
    // The other special effects get assigned to the module so that some can be
    // delayed until after the rubble goes away.
    AssignCommand(GetModule(), DoCollapseEffects(GetLocation(oRubble)));

    // Replace the rubble with a pit.
    DestroyObject(oRubble, 1.0);
    // The pit is already visibly there, we just need some invisible targets for ropes.
    location lPit = GetLocation(GetNearestObjectByTag("WP_PitReturn"));
    object oPit = CreateObject(OBJECT_TYPE_PLACEABLE, "x0_plc_bomb", lPit, FALSE, "PIT");
    SetName(oPit, "deep pit");
    SetLocalString(oPit, "DESTINATION", "WP_DeepPit_Rope");
    // And the north end.
    lPit = GetLocation(GetNearestObjectByTag("WP_PitReturnNorth"));
    oPit = CreateObject(OBJECT_TYPE_PLACEABLE, "x0_plc_bomb", lPit, FALSE, "PIT");
    SetName(oPit, "deep pit");
    SetLocalString(oPit, "DESTINATION", "WP_DeepPit_RopeNorth");
}


// Creates rock explosions and other fun stuff.
void DoCollapseEffects(location lTarget)
{
    object oArea = GetAreaFromLocation(lTarget);
    vector vPos = GetPositionFromLocation(lTarget);
    effect eStoneM = EffectVisualEffect(VFX_COM_CHUNK_STONE_MEDIUM);
    effect eStoneS = EffectVisualEffect(VFX_COM_CHUNK_STONE_SMALL);
    location lApplyAt;

    // Set some stones flying from various places.
    // The top of the pile.
    lApplyAt = Location(oArea, vPos + Vector(0.0, 0.0, 5.0), 0.0);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt);
    DelayCommand(1.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    // "Round one" of explosions.
    lApplyAt = Location(oArea, vPos + Vector(0.8, 0.3, 4.0), 0.0);
    DelayCommand(0.2, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(-0.3, 0.8, 4.0), 0.0);
    DelayCommand(0.25, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt));
    // "Round two"
    lApplyAt = Location(oArea, vPos + Vector(-2.4, 1.3, 2.0), 0.0);
    DelayCommand(0.45, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(-2.3, -1.4, 2.0), 0.0);
    DelayCommand(0.50, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(1.3, -0.9, 3.4), 0.0);
    DelayCommand(0.53, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    // "Round three"
    lApplyAt = Location(oArea, vPos + Vector(-2.0, 2.0, 1.8), 0.0);
    DelayCommand(0.75, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(-2.0, -2.2, 1.7), 0.0);
    DelayCommand(0.77, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(1.9, 2.1, 1.8), 0.0);
    DelayCommand(0.78, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(2.0, -2.0, 1.7), 0.0);
    DelayCommand(0.80, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneS, lApplyAt));
    // "Round four"
    lApplyAt = Location(oArea, vPos + Vector(3.0, 0.2, 1.3), 0.0);
    DelayCommand(0.90, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(-3.0, 0.2, 1.2), 0.0);
    DelayCommand(0.93, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(-0.3, 2.8, 1.3), 0.0);
    DelayCommand(0.96, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));
    lApplyAt = Location(oArea, vPos + Vector(0.5, -2.5, 1.9), 0.0);
    DelayCommand(0.99, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eStoneM, lApplyAt));

    // Make the dust fly.
    DelayCommand(1.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), lTarget));
    DelayCommand(1.5, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SUMMON_MONSTER_1), lTarget));
    DelayCommand(2.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), lTarget));

    // A little extra noise couldn't hurt.
    DelayCommand(1.5, AssignCommand(GetNearestObjectToLocation(OBJECT_TYPE_PLACEABLE, lTarget),
        PlaySound("as_na_rockfallg2")));
}

