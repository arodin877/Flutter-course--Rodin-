import '../domain/entities/machine.dart';

abstract class MachinesEvent {}

class LoadMachines extends MachinesEvent {}

class MachinesUpdated extends MachinesEvent {
  final List<Machine> machines;
  MachinesUpdated(this.machines);
}

class ReportMachineDowntime extends MachinesEvent {
  final String machineId;
  final String reason;
  ReportMachineDowntime({required this.machineId, required this.reason});
}

class SeedDemoMachinesEvent extends MachinesEvent {}