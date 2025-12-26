void main()
{
      DelayCommand(60.0, ActionCloseDoor(OBJECT_SELF));
      DelayCommand(62.0f,SetLocked(OBJECT_SELF,TRUE));
}

