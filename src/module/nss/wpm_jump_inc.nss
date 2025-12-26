
const string ELEM_ELDER = "nw_fireelder";
const string ELEM_HUGE = "nw_firehuge";

void JumpToWP(object pc, object wp);

void CheckJumpResult(object wp);

void JumpToWP(object pc, object wp)
{
    AssignCommand(pc, CheckJumpResult(wp));
    AssignCommand(pc, ActionJumpToObject(wp));

    // associates: platform could get crowded, only bring associates
    // to the last platform
    if ( !GetLocalInt(wp, "LastJumpDest") )
        return;

    object assoc;
    assoc = GetAssociate(ASSOCIATE_TYPE_FAMILIAR, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));

    assoc = GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));

    assoc = GetAssociate(ASSOCIATE_TYPE_SUMMONED, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));

    assoc = GetAssociate(ASSOCIATE_TYPE_DOMINATED, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));
}

void CheckJumpResult(object wp)
{
    object pc = OBJECT_SELF;

    // check if it was a clean jump
    int bonus = 0;

    // determine if any beneficial spells are in effect
    // TODO...

    // determine if there is another PC at dest who can help: +5
    object otherPC = GetNearestCreatureToLocation(
        CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, GetLocation(wp));
    //PrintString("[wpm_jump_inc] nearest PC to dest: " + GetName(otherPC));
    float dist = GetDistanceBetween(otherPC, wp);
    if (pc != otherPC && dist <= 4.0)
    {
        FloatingTextStringOnCreature(GetName(otherPC) + " helped you land, +5 on jump roll", pc, TRUE);
        bonus += 5;
    }
    //else
    //    PrintString("[wpm_jump_inc] distance from dest to nearest PC: " + FloatToString(dist));

    // add str and dex bonuses: probably about +10 total
    int str = GetAbilityModifier(ABILITY_STRENGTH, pc);
    int dex = GetAbilityModifier(ABILITY_DEXTERITY, pc);
    SendMessageToPC(pc, "Jump bonus for strength: " + IntToString(str));
    SendMessageToPC(pc, "Jump bonus for dexterity: " + IntToString(dex));
    bonus = bonus + str + dex;

    int roll = d20();
    int tot = roll + bonus;
    SendMessageToPC(pc, "Jump: " + IntToString(roll) + " + " + IntToString(bonus)
        + " = " + IntToString(tot) + " vs. DC 15-25");

    // assume approx +10 mods for target level, so 11-30-ish
    if (tot < 15)
    {
        // landed partially in the lava: 20d6 fire damage
        FloatingTextStringOnCreature("Jump: " + IntToString(tot) + " vs. DC 15: You landed partially in the lava!", pc, FALSE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage( d6(20), DAMAGE_TYPE_FIRE), pc);
        DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectKnockdown(), pc));
    }
    else if (tot < 20)
    {
        // small splash of lava: 10d6 fire damage
        FloatingTextStringOnCreature("Jump: " + IntToString(tot) + " vs. DC 20: You were splashed by lava!", pc, FALSE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage( d6(10), DAMAGE_TYPE_FIRE), pc);
        DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectKnockdown(), pc));
    }
    else if (tot < 25)
    {
        // fell down on landing
        FloatingTextStringOnCreature("Jump: " + IntToString(tot) + " vs. DC 25: You made a poor landing!", pc, FALSE);
        DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectKnockdown(), pc));
    }
    else
    {
        FloatingTextStringOnCreature("Jump: Success!", pc, FALSE);
        SendMessageToPC(pc, "Jump: " + IntToString(tot) + " vs. DC 15,20,25: Success!");
    }

    // spawn a fire elemental to come out of lava and visit
    if (d3() == 1) // 33% chance
    {
        int lvl = GetLevelByPosition(1, pc)
            + GetLevelByPosition(2, pc)
            + GetLevelByPosition(3, pc);
        object elem;
        if (lvl > 20)
            elem = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(ELEM_ELDER), GetLocation(wp));
        else
            elem = CreateObject(OBJECT_TYPE_CREATURE, GetStringLowerCase(ELEM_HUGE), GetLocation(wp));
        AssignCommand(elem, ActionAttack(pc));
    }
}
