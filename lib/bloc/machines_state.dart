import '../domain/entities/machine.dart';

abstract class MachinesState {}

class MachinesLoading extends MachinesState {}

class MachinesLoaded extends MachinesState {
  final List<Machine> machines;
  MachinesLoaded(this.machines);
}

class MachinesError extends MachinesState {
  final String message;
  MachinesError(this.message);
}