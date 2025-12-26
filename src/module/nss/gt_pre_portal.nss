void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("GT_Portal01");

ActionCastFakeSpellAtLocation(SPELL_NATURES_BALANCE, GetLocation(oTarget), PROJECTILE_PATH_TYPE_DEFAULT);

location lTarget;
oTarget = GetWaypointByTag("GT_SeersRoom");

lTarget = GetLocation(oTarget);

//only do the jump if the location is valid.
//though not flawless, we just check if it is in a valid area.
//the script will stop if the location isn't valid - meaning that
//nothing put after the teleport will fire either.
//the current location won't be stored, either

if (GetAreaFromLocation(lTarget)==OBJECT_INVALID) return;

SetLocalLocation(oPC, "ls_stored_loc", GetLocation(oPC));

oTarget=GetFirstFactionMember(oPC, FALSE);

while (GetIsObjectValid(oTarget))
   {
   AssignCommand(oTarget, ClearAllActions());

   AssignCommand(oTarget, ActionJumpToLocation(lTarget));
   oTarget=GetNextFactionMember(oPC, FALSE);
   }

}


