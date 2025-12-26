// OnSpawn event handler for NPCs that are supposed to spawn in as selctable,
// lootable, but not raisable corpses.
// (I did not see a suitable script in the default resources.)


void main()
{
    SetLootable(OBJECT_SELF, TRUE);
    SetIsDestroyable(FALSE, FALSE, TRUE);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDeath(), OBJECT_SELF);
}

