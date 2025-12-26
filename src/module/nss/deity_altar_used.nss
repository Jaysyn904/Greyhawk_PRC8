// OnUsed script for the altars in the various temples.

// Batching a couple of operations into one delayed call.
void FinishUp(object oAltar, string sAltarOf);


void main()
{
    object oAltar  = OBJECT_SELF;
    object oPlayer = GetLastUsedBy();
    string sAltarOf = GetLocalString(OBJECT_SELF, "Deity");
    // Fill in a default value for the altar's deity since it will be seen by the player.
    if ( sAltarOf == "" )
        sAltarOf = "omnipotent being";

    // Have the PC do a little worship routine.
    AssignCommand(oPlayer, ClearAllActions());
    // Sometimes PCs are banging their heads into the altar, so back up if too close..
    AssignCommand(oPlayer, ActionMoveAwayFromObject(oAltar, FALSE, 1.5));
    AssignCommand(oPlayer, ActionDoCommand(SetFacingPoint(GetPosition(oAltar))));
    // Is anyone out there? :)
    AssignCommand(oPlayer, ActionSpeakString("Oh " + sAltarOf + " bless your humble servant " +GetName(GetLastUsedBy()) + "!" ));
    AssignCommand(oPlayer, ActionPlayAnimation(ANIMATION_LOOPING_WORSHIP, 1.0f, 10.0f));
    AssignCommand(oPlayer, ActionDoCommand(FinishUp(oAltar, sAltarOf)));
}


// Run by the PC.
void FinishUp(object oAltar, string sAltarOf)
{
    object oPlayer = OBJECT_SELF;

    SpeakString("That's enough for today.");

    // Benefits for followers.
    if ( sAltarOf == GetDeity(oPlayer) )
        // Percent chance of benefits, increasing with level.
        if ( d100() < GetLocalInt(GetModule(), "GODCHANCE") + GetHitDice(oPlayer) )
        {
            int nSpell;

            // Eight possible boons, chosen randomly.
            switch( d8() )
            {
                case 1: nSpell = SPELL_AID;             break;
                case 2: nSpell = SPELL_BULLS_STRENGTH;  break;
                case 3: nSpell = SPELL_CATS_GRACE;      break;
                case 4: nSpell = SPELL_EAGLE_SPLEDOR;   break;
                case 5: nSpell = SPELL_ENDURANCE;       break;
                case 6: nSpell = SPELL_ENDURE_ELEMENTS; break;
                case 7: nSpell = SPELL_FOXS_CUNNING;    break;
                case 8: nSpell = SPELL_OWLS_WISDOM;
            }
            AssignCommand(oAltar, ActionCastSpellAtObject(nSpell, oPlayer, METAMAGIC_ANY, TRUE));
        }
}

