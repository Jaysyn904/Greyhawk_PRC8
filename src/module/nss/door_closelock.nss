void main()
{
      DelayCommand(30.0, ActionCloseDoor(OBJECT_SELF));
      DelayCommand(32.0f,SetLocked(OBJECT_SELF,TRUE));
}

