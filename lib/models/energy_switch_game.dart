class EnergySwitchGame {
  final String instruction;
  final List<Device> devices;

  EnergySwitchGame({required this.instruction, required this.devices});
}

class Device {
  final String name;
  bool isOn;
  Device({required this.name, this.isOn = true});
}
