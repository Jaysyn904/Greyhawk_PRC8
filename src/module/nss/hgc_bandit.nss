// give the std bandit a head to drop
void main()
{
    object bandit = OBJECT_SELF;
    object head = CreateItemOnObject("hgc_bandit_head", bandit);
    SetDroppableFlag(head, TRUE);
}
