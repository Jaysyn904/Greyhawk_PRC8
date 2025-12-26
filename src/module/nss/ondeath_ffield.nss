// OnDeath script for the Soul Gem's force field.

void main()
{
    object oArea = GetArea(OBJECT_SELF);
    object oGem = GetNearestObjectByTag("SoulGem");

    // Change the music.
    MusicBattleStop(oArea);
    MusicBackgroundChangeDay(oArea, 1);
    MusicBackgroundChangeNight(oArea, 1);

    // Flag the force field as gone. (Stops the Soul Gem attacks.)
    SetLocalInt(oGem, "ForceFieldDestroyed", 1);

    // The Soul Gem can now be accessed.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_BLINDDEAF), oGem);
    SetUseableFlag(oGem, TRUE);
}

