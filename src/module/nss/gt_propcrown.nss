// gt_propcrown.nss
// This is the custom script that _ss_area_enter calls for the "Bright Lands -
// The Final Tomb of Shattados The Cruel".
// Spawn a prop version of the Scorpion Crown so that PCs can see it atop the
// altar in Shattados area.

const string sAltarTag = "CrownSpawn";
const string sPropTag = "GT_ScorpCrown_Prop";
const string sPropRR = "gt_scorpcrown_2";

vector vCrown = Vector(50.0f, 109.75f, 4.33f);
float fBearing = 180.0f;

void main()
    {
    // If a previous versions of the Crown prop is in the area, remove it.
    object oAltar = GetObjectByTag(sAltarTag);
    object oArea = GetArea(oAltar);
    location lCrown = Location(oArea, vCrown, fBearing);
    object oCrown = GetNearestObjectByTag(sPropTag, oAltar);
    if ( GetIsObjectValid(oCrown) )
        {
        DestroyObject(oCrown);
        }
    CreateObject(OBJECT_TYPE_ITEM, sPropRR, lCrown);
    }
