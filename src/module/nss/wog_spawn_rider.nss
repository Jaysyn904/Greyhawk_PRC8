
// simple wrapper script for mounted NPC OnSpawn event. This
// script calls the original OnSpawn script and the wog_mount_post
// script to apply mounted benefits/penalties. It DOES NOT check if
// the creature is actually mounted (eg has mlunted phenotype).
void main()
{
    PrintString("[wog_spawn_rider] " + GetName(OBJECT_SELF));
    ExecuteScript("nw_c2_default9", OBJECT_SELF);
    ExecuteScript("wog_mount_post", OBJECT_SELF);
}
