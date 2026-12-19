import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/machines_repository.dart';
import '../domain/entities/machine.dart';
import 'machines_event.dart';
import 'machines_state.dart';

class MachinesBloc extends Bloc<MachinesEvent, MachinesState> {
  final MachinesRepository _repository;

  MachinesBloc(this._repository) : super(MachinesLoading()) {
    on<LoadMachines>(_onLoadMachines);
    on<ReportMachineDowntime>(_onReportDowntime);
    on<SeedDemoMachinesEvent>(_onSeedDemo);
  }

  Future<void> _onLoadMachines(
    LoadMachines event,
    Emitter<MachinesState> emit,
  ) async {
    emit(MachinesLoading());
    await emit.forEach<List<Machine>>(
      _repository.watchMachines(),
      onData: (machines) => MachinesLoaded(machines),
      onError: (error, stackTrace) => MachinesError('Ошибка Firebase: $error'),
    );
  }

  Future<void> _onReportDowntime(
    ReportMachineDowntime event,
    Emitter<MachinesState> emit,
  ) async {
    await _repository.reportDowntime(event.machineId, event.reason);
  }

  Future<void> _onSeedDemo(
    SeedDemoMachinesEvent event,
    Emitter<MachinesState> emit,
  ) async {
    await _repository.seedDemoMachines();
  }
}