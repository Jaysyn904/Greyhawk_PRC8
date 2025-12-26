// "Text Appears When" for a PC who earlier failed Volte's door's fear check.

int StartingConditional()
{
    object oPC = GetPCSpeaker();

    // Failed saves are recorded in local ints on the door.
    // Also check for acquiring fear immunity.
    return GetLocalInt(OBJECT_SELF, "FearSaveFailed_" + ObjectToString(oPC))  &&
           !GetIsImmune(oPC, IMMUNITY_TYPE_FEAR);
}

