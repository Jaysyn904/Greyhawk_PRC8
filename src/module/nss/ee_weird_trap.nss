void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));

if (DoOnce==TRUE) return;

SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

object oCaster;
oCaster = GetObjectByTag("MistsofPandemonium");

object oTarget;
oTarget = GetObjectByTag("Weird_WP");

AssignCommand(oCaster, ActionCastSpellAtLocation(SPELL_WEIRD, GetLocation(oTarget), METAMAGIC_ANY, TRUE, PROJECTILE_PATH_TYPE_DEFAULT, FALSE));

}
