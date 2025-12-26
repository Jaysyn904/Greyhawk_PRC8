void main()
{

object oPC = GetLastKiller();

if (!GetIsPC(oPC)) return;

object oCaster;
oCaster = GetObjectByTag("X0_TRAP_ISACG");

object oTarget;
oTarget = oPC;

AssignCommand(oCaster, ActionCastSpellAtObject(SPELL_ISAACS_GREATER_MISSILE_STORM, oTarget, METAMAGIC_ANY, TRUE, 20, PROJECTILE_PATH_TYPE_DEFAULT, FALSE));

}
