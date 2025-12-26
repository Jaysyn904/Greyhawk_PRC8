// quest complete: open thorn wall
const string WP_ESCAPE = "web_centaurEscape";
const string TAG1 = "web_centaur_w1";
const string TAG2 = "web_centaur_w2";

void ActionDestroyWall(object wall, float duration);
void ActionDoit(object wp);

void main()
{
    object rogan = GetObjectByTag("web_centaur");
    object wp = GetObjectByTag(WP_ESCAPE);

    PrintString("[web_centaur_open] found " + GetName(rogan) + " and " + GetTag(wp));
    AssignCommand(rogan, ClearAllActions());
    AssignCommand(rogan, ActionDoit(wp));
}

void ActionDoit(object wp)
{
    object w1 = GetObjectByTag(TAG1);
    object w2 = GetObjectByTag(TAG2);
    PrintString("[web_centaur_open] ActionDoit: found " + GetName(w1) + "," + GetName(w2));
    ActionForceMoveToObject(wp, TRUE, 1.0f, 11.0f);
    // if he gets there early, he will stand there: ok
    DelayCommand(12.0f, ActionPlayAnimation(ANIMATION_LOOPING_CONJURE2, 1.0, 6.0)); // 12-18
    DelayCommand(15.0, ActionDestroyWall(w1, 6.0f)); // 15-21
    DelayCommand(15.0, ActionDestroyWall(w2, 6.0f)); // 15-21
    DelayCommand(20.0, ActionSpeakString("Farewell, my friends!")); // 20

    // this will cause rogan to not respawn for some time
    // like other things controlled by the _ss_area_spawns script
    // plus the walls only get created if rogan is there so the area
    // remains clear for awhile (4 hours RT, iirc)
    DelayCommand(21.0, DestroyObject(OBJECT_SELF)); // 21
}

void ActionDestroyWall(object wall, float duration)
{
    PrintString("[web_centaur_open] ActionDestroyWall: destroying " + GetTag(wall));
    effect viz = EffectVisualEffect(VFX_FNF_DISPEL_DISJUNCTION);
    location loc = GetLocation(wall);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, viz, loc, duration);
    SetPlotFlag(wall, FALSE);
    DestroyObject(wall);
}
