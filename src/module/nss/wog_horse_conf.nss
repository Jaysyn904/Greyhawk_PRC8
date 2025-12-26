void main()
{
    object oMod = OBJECT_SELF;
    SetLocalInt(oMod,"bX3_MOUNT_NO_ZAXIS",TRUE);

    // allow rest while mounted?
    // FALSE means dismount to rest
    SetLocalInt(oMod, "X3_MOUNT_NO_REST_DISMOUNT", FALSE);

    // disable despawn on rest for paladin mount? NO or it lasts forever and they
    // can get an army (FALSE emans despawn on rest)
    SetLocalInt(oMod, "X3_MOUNT_NO_REST_DESPAWN", FALSE);

    // check and disallow shapeshifting while mounted
    SetLocalInt(oMod, "X3_NO_SHAPESHIFT_SPELL_CHECK", FALSE);

    // * This tells how long you have left in seconds before you will be force-mounted
    // * if you got stuck while moving to horse in mounting procedure, unless you
    // * are using X3_HORSE_ACT_VS_DELAY method, where you can interrupt your movement
    // * before reaching the mounting spot.
    //SetLocalFloat(oMod),"fX3_TIMEOUT_TO_MOUNT",12.0f);

    // * Once per fX3_FREQUENCY (default = 1.0s) seconds character will retry to
    // * get on the right path when moving to horse in case he gets stuck or
    // * something makes him temporarily stuck, if he doesnt get to horse in
    // * fX3_TIMEOUT_TO_MOUNT seconds, he is forced to mount.
    //SetLocalFloat(oMod),"fX3_FREQUENCY",2.0);

    // * Use this if you want characters to be able to interrupt the mounting
    // * procedure before they get to the horse (ie. by clicking on the ground).
    SetLocalInt(oMod,"X3_HORSE_ACT_VS_DELAY",TRUE);

    // * Use horse's inventory as a storage for saddlebag content.
    //SetLocalInt(oMod,"X3_HORSE_ENABLE_SADDLEBAGS",TRUE);

    // * Dont forget to place the storage waypoint for this to work!
    //SetLocalString(oMod, "X3_SADDLEBAG_DATABASE", "NAME");

    // * Doesnt apply speed bonus when mounted.
    //SetLocalInt(oMod, "X3_HORSE_DISABLE_SPEED", TRUE);

    // * Mounts are allowed in exterior areas only.
    SetLocalInt(oMod, "X3_MOUNTS_EXTERNAL_ONLY", TRUE);
    //SetLocalInt(oMod, "X3_MOUNTS_NO_UNDERGROUND", TRUE);

    // override above and allow horses in server entrance
    object entrance = GetAreaFromLocation(GetStartingLocation());
    if (GetIsObjectValid(entrance))
    {
        SetLocalInt(entrance, "WOG_HORSE_START", TRUE);
        SetLocalInt(entrance, "X3_MOUNT_OK_EXCEPTION", TRUE);
    }


    // * Possible trouble-shoot for situation when players would be left in an
    // * uncommandable state (it should never happen however)
    //SetLocalInt(oMod,"X3_NO_MOUNT_COMMANDABLE",TRUE);

    // configure a wrapper paladin warhorse summoning script
    SetLocalString(oMod, "X3_PALMOUNT_SUMMONOVR", "wog_mount_pal");

    // a tunable delay used in wog_horse_init (called from module onenter)
    SetLocalInt(oMod, "HORSE_INIT_DELAY", 0);

    // when true, horse scripts log to DMs via SendMessageToAllDMs
    SetLocalInt(oMod, "HORSE_DEBUG", FALSE);
    // when true, horse scripts write to log file (debug takes priority)
    SetLocalInt(oMod, "HORSE_LOG", FALSE);

    // work-around for when ELC strips the creature skin on login
    // true==enabled
    SetLocalInt(oMod, "HORSE_ELC_HACK", TRUE);

    // when enabled, the wog_horsedealer convo will allow the purchase
    // of horses and paladins will be able to summon mounts
    SetLocalInt(oMod, "HORSE_ENABLED", TRUE);
}
