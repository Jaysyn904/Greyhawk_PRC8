#include "_mod_include"

// insanity relapse
void insanity(object pc, int dc)
{
    if ( WillSave(pc, dc) )
    {
        SendMessageToPC(pc, "You seem to have recovered from your insanity.");
        return;
    }

    // relapse
    effect e = EffectConfused();
    e = EffectLinkEffects(e, EffectVisualEffect(VFX_IMP_CONFUSION_S));
    int durType = DURATION_TYPE_PERMANENT;
    float dur = RoundsToSeconds(d6(4));
    ApplyEffectToObject(durType, e, pc, dur);
    SendMessageToPC(pc, "You are still insane.");

    // delay next onset of insanity: this could be nasty as it might fire when the
    // PC is resting... or in combat...
    float delay = RoundsToSeconds(d6(4)) + dur;
    DelayCommand(delay, insanity(pc, dc-1));
}

void applySymbolToTarget(string symbol, int dc, object target)
{
    if (d20() + 40 < GetSpellResistance(target))
        return;

    if (WillSave(target, dc, SAVING_THROW_TYPE_MIND_SPELLS))
    {
        ApplyEffectToObject(DURATION_TYPE_INSTANT,
            EffectVisualEffect(VFX_IMP_WILL_SAVING_THROW_USE), target);
        return;
    }

    int durType = DURATION_TYPE_TEMPORARY;
    float dur = 0.0;
    effect e;
    string msg;
    if (dbg) PrintString("[wpm_symbol_enter] symbol: " + symbol + " target: " + GetName(target));

    if (symbol == "pain")
    {
        // -4 AB, -4 damage, 25% movement penalty
        effect e1 = EffectAttackDecrease(4);
        effect e2 = EffectDamageDecrease(4);
        effect e3 = EffectMovementSpeedDecrease(25);
        e = EffectLinkEffects(e1, EffectLinkEffects(e2, e3));
        e = EffectLinkEffects(e, EffectVisualEffect(VFX_IMP_BLIND_DEAF_M));
        dur = HoursToSeconds(8);
        msg = "You are wracked with pain by the strange and contorted writings of the symbol that leaves you weakened and shaky.";
    }
    else if (symbol == "sleep")
    {
        e = EffectSleep();
        e = EffectLinkEffects(e, EffectVisualEffect(VFX_IMP_SLEEP));
        dur = RoundsToSeconds(d6(2));
        msg = "You are overwhelmed by the strange and contorted writings of the symbol and must sleep.";
    }
    else if (symbol == "insanity")
    {
        e = EffectConfused();
        e = EffectLinkEffects(e, EffectVisualEffect(VFX_IMP_CONFUSION_S));
        dur = RoundsToSeconds(d6(4));
        msg = "You are driven mad by the strange and contorted writings of the symbol.";

        // delay next onset of insanity
        if ( GetIsPC(target) )
        {
            float delay = RoundsToSeconds(d6(4)) + dur;
            DelayCommand(delay, insanity(target, dc-1));
        }
    }
    else if (symbol == "stunning")
    {
        e = EffectStunned();
        e = EffectLinkEffects(e, EffectVisualEffect(VFX_IMP_STUN));
        dur = RoundsToSeconds(d6(2));
        msg = "You are stunned by the strange and contorted writings of the symbol.";
    }
    if (GetIsPC(target))
        SendMessageToPC(target, msg);

    ApplyEffectToObject(durType, e, target, dur);
}

void main()
{
    object creature = GetEnteringObject();
    object trig = OBJECT_SELF;

    string symbol = GetLocalString(trig, "Symbol");
    if ( GetLocalInt(trig, "Disabled") )
    {
        if (dbg) PrintString("[wpm_etrusca_enter] symbol of " + symbol + " disabled");
        return;
    }

    if ( !GetIsPC(GetFactionLeader(creature)) )
        return;

    location loc = GetLocation(creature);
    effect ve = EffectVisualEffect(VFX_FNF_HOWL_WAR_CRY);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, ve, loc);

    object target = GetFirstFactionMember(creature);
    while ( GetIsObjectValid(target) )
    {
        if (dbg) PrintString("[wpm_symbol_enter] target: " + GetName(target));
        int dc = 22;
        if (GetDistanceBetween(trig, target) <= 20.0)
            applySymbolToTarget(symbol, dc, target);
        target = GetNextFactionMember(creature);
    }
}
