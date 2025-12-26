void main()
{

    object oPC = GetPCSpeaker();
    object oTarget;
    oTarget = oPC;
    ActionCastSpellAtObject(SPELL_CURE_SERIOUS_WOUNDS, oTarget, METAMAGIC_ANY, TRUE, 0,
    PROJECTILE_PATH_TYPE_DEFAULT, FALSE);

}
