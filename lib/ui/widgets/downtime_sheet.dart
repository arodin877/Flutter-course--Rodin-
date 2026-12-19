import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/machines_bloc.dart';
import '../../bloc/machines_event.dart';
import '../../domain/entities/machine.dart';

class DowntimeSheet extends StatelessWidget {
  final String machineId;

  const DowntimeSheet({super.key, required this.machineId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Учёт простоя · Выберите причину',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...kIdleReasons.map(
            (reason) => ListTile(
              dense: true,
              title: Text(reason),
              leading: const Icon(Icons.pause_circle_outline, size: 20),
              onTap: () {
                context.read<MachinesBloc>().add(
                      ReportMachineDowntime(machineId: machineId, reason: reason),
                    );
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}