// setup script for descent into the depths; this script pseudio-randomly
// positions 3 areas between the start and the drow fort

#include "_mod_include"

// tags for doors
const string DF_SE = "desc_dfExitSE";
const string DF_SW = "desc_dfExitSW";

const string DG_S = "desc_dgExitS";
const string DG_NW = "desc_dgExitNW";
const string DG_NE = "desc_dgExitNE";

const string MF_S = "desc_mfExitS";
const string MF_NW = "desc_mfExitNW";
const string MF_NE = "desc_mfExitNE";

const string KT_S = "desc_ktExitS";
const string KT_NW = "desc_ktExitNW";
const string KT_NE = "desc_ktExitNE";

const string SC1 = "desc_sc1ExitS"; // always hooked to DG area
const string SC2 = "desc_sc2ExitS"; // randomly hooked to MF or KT

const string DESC_START = "desc_startExitN";

void debug(object door);

void main()
{
    object area = OBJECT_SELF;
    object pc = GetEnteringObject();

    //if ( !GetCausesSpawn(pc) )
    //    return;

    if (dbg) PrintString("[desc_setup] " + GetName(area) + ": " + GetName(pc));

    // find all doors we need to config
    object startN = GetObjectByTag(DESC_START);
    if ( GetIsObjectValid(GetLocalObject(startN, "dest")) )
    {
        PrintString("[desc_setup] setup already done... exiting immediately");
        return;
    }
    object dfSE = GetObjectByTag(DF_SE);
    object dfSW = GetObjectByTag(DF_SW);
    object mfNE = GetObjectByTag(MF_NE);
    object mfNW = GetObjectByTag(MF_NW);
    object mfS  = GetObjectByTag(MF_S);
    object ktNE = GetObjectByTag(KT_NE);
    object ktNW = GetObjectByTag(KT_NW);
    object ktS  = GetObjectByTag(KT_S);
    object dgNE = GetObjectByTag(DG_NE);
    object dgNW = GetObjectByTag(DG_NW);
    object dgS  = GetObjectByTag(DG_S);
    object sc1 = GetObjectByTag(SC1);
    object sc2 = GetObjectByTag(SC2);


    // place DG east or west
    int dgEast = (d2() == 1);
    if (dgEast)
    {
        SetLocalObject(dgNE, "dest", sc1);
        SetLocalObject(sc1, "dest", dgNE);
        SetLocalObject(dgNW, "dest", dfSE);
        SetLocalObject(dfSE, "dest", dgNW);
    }
    else // west
    {
        SetLocalObject(dgNW, "dest", sc1);
        SetLocalObject(sc1, "dest", dgNW);
        SetLocalObject(dgNE, "dest", dfSW);
        SetLocalObject(dfSW, "dest", dgNE);
    }
    int mfSouth = (d2() == 1);
    int ktSouth = !mfSouth;
    if (mfSouth)
    {
        SetLocalObject(mfS, "dest", startN);
        SetLocalObject(startN, "dest", mfS);
        if (dgEast)
        {
            SetLocalObject(mfNE, "dest", dgS);
            SetLocalObject(dgS, "dest", mfNE);
            // mf to kt
            SetLocalObject(mfNW, "dest", ktS);
            SetLocalObject(ktS, "dest", mfNW);
        }
        else
        {
            SetLocalObject(dgS, "dest", mfNW);
            SetLocalObject(mfNW, "dest", dgS);
            // mf to kt
            SetLocalObject(mfNE, "dest", ktS);
            SetLocalObject(ktS, "dest", mfNE);
        }
    }
    else if (dgEast) // MF west
    {
        SetLocalObject(mfNW, "dest", sc2);
        SetLocalObject(sc2, "dest", mfNW);
        SetLocalObject(mfNE, "dest", dfSW);
        SetLocalObject(dfSW, "dest", mfNE);
    }
    else // MF east
    {
        SetLocalObject(mfNE, "dest", sc2);
        SetLocalObject(sc2, "dest", mfNE);
        SetLocalObject(mfNW, "dest", dfSE);
        SetLocalObject(dfSE, "dest", mfNW);
    }

    if (ktSouth)
    {
        SetLocalObject(ktS, "dest", startN);
        SetLocalObject(startN, "dest", ktS);
        if (dgEast)
        {
            SetLocalObject(ktNE, "dest", dgS);
            SetLocalObject(dgS, "dest", ktNE);
            // kt to mf
            SetLocalObject(ktNW, "dest", mfS);
            SetLocalObject(mfS, "dest", ktNW);

        }
        else
        {
            SetLocalObject(dgS, "dest", ktNW);
            SetLocalObject(ktNW, "dest", dgS);
            // kt to mf
            SetLocalObject(ktNE, "dest", mfS);
            SetLocalObject(mfS, "dest", ktNE);
        }
    }
    else if (dgEast) // KT west
    {
        SetLocalObject(ktNW, "dest", sc2);
        SetLocalObject(sc2, "dest", ktNW);
        SetLocalObject(ktNE, "dest", dfSW);
        SetLocalObject(dfSW, "dest", ktNE);
    }
    else // KT east
    {
        SetLocalObject(ktNE, "dest", sc2);
        SetLocalObject(sc2, "dest", ktNE);
        SetLocalObject(ktNW, "dest", dfSE);
        SetLocalObject(dfSE, "dest", ktNW);
    }

    // print out established links
    debug( dfSE );
    debug( dfSW );
    debug( mfNE );
    debug( mfNW );
    debug( mfS );
    debug( ktNE );
    debug( ktNW );
    debug( ktS );
    debug( dgNE );
    debug( dgNW );
    debug( dgS );
    debug( sc1 );
    debug( sc2 );
    debug( startN );

}

void debug(object door)
{
    string src = GetTag(door);
    string dest = GetTag( GetLocalObject(door, "dest") );
    PrintString("[desc_setup] " + src + " -> " + dest);

}
