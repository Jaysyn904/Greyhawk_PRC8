//Dm Wise, 7-19-10
//Yet Another trap in the Fire temple of ToEE
//This trap can be deactivated only by someone switching the floor
//lever located north of the Fire Bowls

void main()
{

    object oPC = GetEnteringObject();
    if (!GetIsPC(oPC)) return;

    //Casters are invisible objects placed upon Tileset Firebowls
    object oCaster;
    oCaster = GetNearestObjectByTag("EE_FireTempTrap");
    object oTarget;
    oTarget = oPC;
    AssignCommand(oCaster, ActionCastSpellAtObject(SPELL_FIREBALL, oTarget, METAMAGIC_ANY, TRUE, 5, PROJECTILE_PATH_TYPE_DEFAULT, TRUE));

}
