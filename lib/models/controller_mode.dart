enum ControllerMode {
  gestureSwipe,
  directionalButtons;

  static ControllerMode fromStorage(String? value) {
    return values.where((mode) => mode.name == value).firstOrNull ??
        ControllerMode.directionalButtons;
  }
}
