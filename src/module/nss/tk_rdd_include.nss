///////////////////////////////////////////////////////////////////////////////
// tk_rdd_include.nss
//
// Created by: The Krit
// Created: 10/11/07
// Updated: 01/2017
///////////////////////////////////////////////////////////////////////////////


// The tag of an undroppable item on which data will be stored persistently.
const string RDD_DATA_TAG = "dmstartingtoken";

// The name of a local integer that will store a code indicating the RDD variant.
// It is stored on the item indicated by RDD_DATA_TAG.
// While most codes are not human readable, a DM could manually set this to -1,
// which would cause a recalculation the next time the PC gains a RDD level.
// (A DM could also delete this variable after RDD 1 is taken, which would opt
// the PC out of RDD variants.)
const string LV_RDD_INFO = "RDD_Code";

// The name of a local integer that will track RDD level. It is stored on the
// item indicated by RDD_DATA_TAG.
// This is used to guard against firing the RDD level-up stuff when taking a
// level in another class. (If a DM removes an RDD level, it might be desirable
// to delete this variable as well.)
const string LV_RDD_LEVEL = "RDD_Level";

// Returns a code for the RDD variant that oPC should have.
// This is normally only called by RDD_OnLevel(). Other functions should get
// the code via RDD_GetVariantCode().
int RDD_CalculateVariantCode(object oPC);
int RDD_CalculateVariantCode(object oPC)
{
    // In case something goes wrong, default to standard RDD.
    int nWing = CREATURE_WING_TYPE_DRAGON;
    int nBreath = DAMAGE_TYPE_FIRE;

    // Determine the variant to use.
    int nGoodEvil = GetAlignmentGoodEvil(oPC);
    int nLawChaos = GetAlignmentLawChaos(oPC);
    switch ( nGoodEvil ) {
        case ALIGNMENT_GOOD:
            switch ( nLawChaos ) {
                case ALIGNMENT_LAWFUL:   nWing = 63;  nBreath = DAMAGE_TYPE_FIRE;        break;  // Gold
                case ALIGNMENT_NEUTRAL:  nWing = 60;  nBreath = DAMAGE_TYPE_ELECTRICAL;  break;  // Bronze
                case ALIGNMENT_CHAOTIC:  nWing = 61;  nBreath = DAMAGE_TYPE_ACID;        break;  // Copper
            }
            break;

        case ALIGNMENT_NEUTRAL:
            switch ( nLawChaos ) {
                case ALIGNMENT_LAWFUL:   nWing = 66;  nBreath = DAMAGE_TYPE_ACID;  break;  // Green
                case ALIGNMENT_NEUTRAL:  nWing = 18;  nBreath = 0;                 break;  // Prismatic; random breath
                case ALIGNMENT_CHAOTIC:  nWing = 64;  nBreath = DAMAGE_TYPE_COLD;  break;  // White
            }
            break;

        case ALIGNMENT_EVIL:
            switch ( nLawChaos ) {
                case ALIGNMENT_LAWFUL:   nWing = 67;  nBreath = DAMAGE_TYPE_ELECTRICAL;  break;  // Blue
                case ALIGNMENT_NEUTRAL:  nWing = 65;  nBreath = DAMAGE_TYPE_ACID;        break;  // Black
                case ALIGNMENT_CHAOTIC:  nWing = 68;  nBreath = DAMAGE_TYPE_FIRE;        break;  // Red
            }
            break;
    }

    // Combine the data into a single code.
    return  nWing            | // Dragon wing indices can go up to 78 (7 bits).
           (nBreath   <<  7) | // DAMAGE_TYPE_* is a bit field with 13 positions
           (nLawChaos << 20) | // Possible values: 1, 2, 3 (2 bits)
           (nGoodEvil << 22);  // Possible values: 1, 4, 5 (3 bits)
           // 25 bits used in total.
}


// Returns a code for the RDD variant that oPC is recorded as having.
// If the returned code is not positive, the BioWare default RDD should be assumed.
int RDD_GetVariantCode(object oPC);
int RDD_GetVariantCode(object oPC)
{
    object oData = GetItemPossessedBy(oPC, RDD_DATA_TAG);
    int nCode = GetLocalInt(oData, LV_RDD_INFO);
    if ( nCode < 0 ) {
        // A DM flagged this PC as needing the code recalculated.
        nCode = RDD_CalculateVariantCode(oPC);
        SetLocalInt(oData, LV_RDD_INFO, nCode);
    }
    return nCode;
}


// Extracts the wing type from a RDD variant code.
int RDD_GetWing(int nCode);
int RDD_GetWing(int nCode)
{
    return nCode & 0x7F;
}


// Extracts the breath damage type from a RDD variant code.
int RDD_GetBreath(int nCode);
int RDD_GetBreath(int nCode)
{
    return (nCode >> 7) & 0x1FFF;
}


// Extracts the law-chaos alignment from a RDD variant code.
int RDD_GetLawChaos(int nCode);
int RDD_GetLawChaos(int nCode)
{
    return (nCode >> 20) & 0x03;
}


// Extracts the good-evil alignment from a RDD variant code.
int RDD_GetGoodEvil(int nCode);
int RDD_GetGoodEvil(int nCode)
{
    return (nCode >> 22) & 0x07;
}


// Records the given code for a RDD variant on oPC (persistently).
void RDD_SetVariantCode(object oPC, int nCode);
void RDD_SetVariantCode(object oPC, int nCode)
{
    SetLocalInt(GetItemPossessedBy(oPC, RDD_DATA_TAG), LV_RDD_INFO, nCode);
}


// To be called when a character takes a level in RDD.
// If this is called just when an RDD level is taken, go ahead and pass TRUE for
// bSkipTracking. Otherwise, this function will do its own tracking of when a
// RDD level is being taken.
void RDD_OnLevel(object oPC, int bSkipTracking = FALSE);
void RDD_OnLevel(object oPC, int bSkipTracking = FALSE)
{
    object oData = OBJECT_INVALID;

    // We can skip non-RDDs.
    int nLevel = GetLevelByClass(CLASS_TYPE_DRAGON_DISCIPLE, oPC);
    if ( nLevel < 1 )
        return;

    if ( !bSkipTracking ) {
        // This is not going to work without an item on which data is stored.
        oData = GetItemPossessedBy(oPC, RDD_DATA_TAG);
        if ( OBJECT_INVALID == oData )
            return;
        // We can skip PCs not gaining a level in RDD.
        if ( GetLocalInt(oData, LV_RDD_LEVEL) == nLevel )
            return;
        // Update the tracking.
        SetLocalInt(oData, LV_RDD_LEVEL, nLevel);
    }

    // Which variant are we dealing with?
    int nCode = RDD_GetVariantCode(oPC);

    // Should we configure the RDD variant?
    if ( (nLevel == 1  &&  nCode == 0) ) {
        nCode = RDD_CalculateVariantCode(oPC);
        RDD_SetVariantCode(oPC, nCode);
    }

    // Time to set the wings?
    if ( nLevel == 9  &&  nCode > 0) {
        int nWing = RDD_GetWing(nCode);
        if ( nWing > 0 )
            SetCreatureWingType(nWing, oPC);
    }
}

