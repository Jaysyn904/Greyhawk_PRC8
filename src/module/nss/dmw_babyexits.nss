//Baby exits and takes Medallion

void main()
{

object oPC = GetPCSpeaker();
object oItem;
oItem = GetFirstItemInInventory(oPC);

    while (GetIsObjectValid(oItem))
        {
            if (GetTag(oItem)=="DMW_ThornMedallion") DestroyObject(oItem);
            oItem = GetNextItemInInventory(oPC);
        }

object oTarget;
oTarget = OBJECT_SELF;

int nInt;
nInt = GetObjectType(oTarget);
ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), GetLocation(oTarget));
DestroyObject(oTarget, 5.0);

}

