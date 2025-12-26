void main()
{
    object oTarget;

    // Get the creature who triggered this event.
    object oPC = GetLastUsedBy();

    // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // Unlock and open "Level5toLevel6".
    oTarget = GetObjectByTag("Level5toLevel6");
    SetLocked(oTarget, FALSE);
    AssignCommand(oTarget, ActionOpenDoor(oTarget));

    // Have us cast Mordenkainen's Disjunction.
    DelayCommand(1.0, ActionCastSpellAtObject(SPELL_MORDENKAINENS_DISJUNCTION, oPC, METAMAGIC_ANY, TRUE));
}
