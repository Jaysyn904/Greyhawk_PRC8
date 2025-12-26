// action 1: attack the ship

const string ROPE = "pir_nu_rope";
const string ROPE_LOC_TAG = "WP_pir_ropeloc";

void PrepRope(location loc);
void ActionDelayedJump(object wp1, object wp2);
void dramaticSeaBattle(object wp1, object wp2, object balix, object spkr);
void quickSeaBattle(object ignore, object wp2, object balix, object spkr);

void main()
{
    object balix = OBJECT_SELF;
    object spkr = GetPCSpeaker();
    object wp1 = GetObjectByTag("WP_pir_shipahoy");
    object wp2 = GetObjectByTag("WP_pir_seabattle");

    if (GetTag(GetArea(balix)) == "pir_shipahoy")
        dramaticSeaBattle(wp1, wp2, balix, spkr);
    else
        quickSeaBattle(wp1, wp2, balix, spkr);
}

void quickSeaBattle(object ignore, object wp2, object balix, object spkr)
{
    object area = GetArea(spkr);
    location dest = GetLocation(wp2);
    object pc = GetFirstFactionMember(spkr, TRUE);
    while ( GetIsObjectValid(pc) )
    {
        SetLocalInt(pc, "PirateShipAttacked", TRUE);
        if ( area == GetArea(pc) )
        {
            AssignCommand(pc, ClearAllActions());
            AssignCommand(pc, ActionJumpToLocation(dest));
        }
        pc = GetNextFactionMember(pc, TRUE);
    }
}

void dramaticSeaBattle(object wp1, object wp2, object balix, object spkr)
{
    float dt = 3.0;
    DelayCommand(dt, ActionSpeakString("Haul in the main sheet!"));
    dt += 3.0;
    DelayCommand(dt, ActionSpeakString("Prepare the ropes!"));
    dt += 1.0;

    int n = 1;
    object rwp = GetNearestObjectByTag(ROPE_LOC_TAG, balix, n);
    while ( GetIsObjectValid(rwp) )
    {
        location rloc = GetLocation(rwp);
        DelayCommand(dt, PrepRope(rloc));
        dt += 1.0;
        n++;
        rwp = GetNearestObjectByTag(ROPE_LOC_TAG, balix, n);
    }
    dt += 3.0;
    DelayCommand(dt, ActionSpeakString("Take position near the ropes men..."));
    dt += 6.0;

    object area = GetArea(spkr);
    object pc = GetFirstFactionMember(spkr, TRUE);
    while ( GetIsObjectValid(pc) )
    {
        SetLocalInt(pc, "PirateShipAttacked", TRUE);
        if ( area == GetArea(pc) )
            DelayCommand(dt, AssignCommand(pc, ActionDelayedJump(wp1, wp2)));
        pc = GetNextFactionMember(pc, TRUE);
    }
}

void PrepRope(location loc)
{
    object rope = CreateObject(OBJECT_TYPE_PLACEABLE, ROPE, loc, TRUE, "noc_tmp_placeable");
    SetName(rope, "");
}

// find position relative to wp1 and return same position relative to wp2
location findDestination(object wp1, object wp2, object pc)
{
    vector p = GetPosition(pc);
    vector pos1 = GetPosition(wp1);
    float dx = p.x - pos1.x;
    float dy = p.y - pos1.y;
    float dz = p.z - pos1.z;
    vector pos2 = GetPosition(wp2);
    vector p2 = Vector(pos2.x + dx, pos2.y + dy, pos2.z + dz);
    location ret = Location(GetArea(wp2), p2, GetFacing(pc));
    PrintString("[pir_balix_a1] positions of: wp1, wp2, pc, ret");
    PrintVector(pos1, FALSE);
    PrintVector(pos2, FALSE);
    PrintVector(p, FALSE);
    PrintVector(p2, FALSE);
    return ret;
}

void ActionDelayedJump(object wp1, object wp2)
{
    object pc = OBJECT_SELF;
    location dest = findDestination(wp1, wp2, pc);
    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionJumpToLocation(dest));
}


