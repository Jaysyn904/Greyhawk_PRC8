
//Put this on action taken in the conversation editor
void main()
{

object oPC = GetPCSpeaker();

SetCutsceneMode(oPC, TRUE);

FadeToBlack(oPC, FADE_SPEED_SLOW);

SetCameraMode(oPC, CAMERA_MODE_CHASE_CAMERA);

object oTarget;
oTarget = GetObjectByTag("Glenda");

//Visual effects can't be applied to waypoints, so if it is a WP
//the VFX will be applied to the WP's location instead

int nInt;
nInt = GetObjectType(oTarget);

if (nInt != OBJECT_TYPE_WAYPOINT) ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), oTarget);
else ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), GetLocation(oTarget));

DestroyObject(oTarget, 3.0);

SetCutsceneMode(oPC, FALSE);

FadeFromBlack(oPC);

}
