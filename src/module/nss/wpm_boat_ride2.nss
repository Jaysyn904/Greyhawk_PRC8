void main()
{
    object pc = GetPCSpeaker();
    object wp = GetObjectByTag("WPM_BlutoAmbushN");
    AssignCommand(pc, ActionJumpToObject(wp, FALSE));

    // associates:
    object assoc;
    assoc = GetAssociate(ASSOCIATE_TYPE_FAMILIAR, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));

    assoc = GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));

    assoc = GetAssociate(ASSOCIATE_TYPE_SUMMONED, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));

    assoc = GetAssociate(ASSOCIATE_TYPE_DOMINATED, pc);
    if ( GetIsObjectValid(assoc) )
        AssignCommand(assoc, ActionJumpToObject(wp, FALSE));
}
