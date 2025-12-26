// trigger that causes tiefling wizard to buff
const string TAG = "bkf_tiefwiz";

void main()
{
    object entered = GetEnteringObject();
    if ( !GetIsPC(entered) )
        return;
    object wiz = GetNearestObjectByTag(TAG, OBJECT_SELF);
    PrintString("[bkf_tiefwiz] found: " + GetTag(wiz));
    if ( !GetIsObjectValid(wiz) )
        return;

    talent t;

    t = TalentSpell(SPELL_ENDURE_ELEMENTS);
    AssignCommand(wiz, ActionUseTalentOnObject(t, wiz));

    t = TalentSpell(SPELL_MAGE_ARMOR);
    AssignCommand(wiz, ActionUseTalentOnObject(t, wiz));

    t = TalentSpell(SPELL_FLAME_WEAPON);
    AssignCommand(wiz, ActionUseTalentOnObject(t, wiz));

    t = TalentSpell(SPELL_GHOSTLY_VISAGE);
    AssignCommand(wiz, ActionUseTalentOnObject(t, wiz));

    t = TalentSpell(SPELL_SHIELD);
    AssignCommand(wiz, ActionUseTalentOnObject(t, wiz));

    t = TalentSpell(SPELL_INVISIBILITY);
    AssignCommand(wiz, ActionUseTalentOnObject(t, wiz));
}
