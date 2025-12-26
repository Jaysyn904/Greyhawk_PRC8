// tag all PCs in party as having killed the witch and found out about
// Scurvy Jack
#include "noc_quest_inc"
const string msg = "Damn! I knew I should never have got myself involved with that low-life scum Scurvy Jack and his zombie plan!";

void unsummonFamiliar(object master);

void unsummonFamiliar(object master)
{
    int n = 1;
    object fam = GetAssociate(ASSOCIATE_TYPE_FAMILIAR);
    if ( GetIsObjectValid(fam) )
    {
        effect viz = EffectVisualEffect(VFX_IMP_UNSUMMON);
        ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, viz, GetLocation(fam), 3.0f);
        DestroyObject(fam, 1.5f);
    }
}

void main()
{
    SpeakString(msg, TALKVOLUME_TALK);

    // find/destroy familiar
    unsummonFamiliar(OBJECT_SELF);

    object killer = GetLastKiller();
    object master = GetMaster(killer);
    object pc = killer;
    if ( GetIsObjectValid(master) )
        pc = master;
    ForeachPartyMember(pc, "dmstartingtoken", "dmstartingtoken",
            "pir_witch_quest", 2);
    ExecuteScript("nw_c2_default7", OBJECT_SELF);
}
