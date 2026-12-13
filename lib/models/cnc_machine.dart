import 'package:flutter/material.dart';

enum MachineStatus { working, warning, alert, idle }

class CncMachine {
  final String id;
  final String name;
  final String controller;
  final String operation;
  final String program;     // Текущая УП (как в WINNUM / CNCVision)
  final String mode;        // Режим: AUTO, JOG, MDI
  final int feedOverride;   // Коррекция подачи F (%)
  final int spindleOverride;// Коррекция шпинделя S (%)
  final int partsCount;     // Изготовлено деталей
  final MachineStatus status;
  final String? alertMessage;
  final String? idleReason;
  final List<double> temperatureData;
  final List<double> speedData;
  final List<double> loadData;

  CncMachine({
    required this.id,
    required this.name,
    required this.controller,
    required this.operation,
    required this.program,
    required this.mode,
    required this.feedOverride,
    required this.spindleOverride,
    required this.partsCount,
    required this.status,
    this.alertMessage,
    this.idleReason,
    required this.temperatureData,
    required this.speedData,
    required this.loadData,
  });

  factory CncMachine.fromFirestore(String docId, Map<String, dynamic> data) {
    return CncMachine(
      id: docId,
      name: data['name'] ?? 'Станок',
      controller: data['controller'] ?? 'ЧПУ',
      operation: data['operation'] ?? '-',
      program: data['program'] ?? 'O0000',
      mode: data['mode'] ?? 'AUTO',
      feedOverride: (data['feedOverride'] ?? 100) as int,
      spindleOverride: (data['spindleOverride'] ?? 100) as int,
      partsCount: (data['partsCount'] ?? 0) as int,
      status: _parseStatus(data['status']),
      alertMessage: data['alertMessage'],
      idleReason: data['idleReason'],
      temperatureData: _toDoubleList(data['temperatureData']),
      speedData: _toDoubleList(data['speedData']),
      loadData: _toDoubleList(data['loadData']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'controller': controller,
      'operation': operation,
      'program': program,
      'mode': mode,
      'feedOverride': feedOverride,
      'spindleOverride': spindleOverride,
      'partsCount': partsCount,
      'status': status.name,
      'alertMessage': alertMessage,
      'idleReason': idleReason,
      'temperatureData': temperatureData,
      'speedData': speedData,
      'loadData': loadData,
    };
  }

  static MachineStatus _parseStatus(String? value) {
    return MachineStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MachineStatus.idle,
    );
  }

  static List<double> _toDoubleList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => (e as num).toDouble()).toList();
    }
    return [0, 0];
  }

  Color get statusColor {
    switch (status) {
      case MachineStatus.working:
        return const Color(0xFF10B981);
      case MachineStatus.warning:
        return const Color(0xFFF59E0B);
      case MachineStatus.alert:
        return const Color(0xFFEF4444);
      case MachineStatus.idle:
        return const Color(0xFF64748B);
    }
  }

  String get statusText {
    switch (status) {
      case MachineStatus.working:
        return 'В работе';
      case MachineStatus.warning:
        return 'Внимание';
      case MachineStatus.alert:
        return 'Сбой корреляции';
      case MachineStatus.idle:
        return 'Простой';
    }
  }
}

const List<String> kIdleReasons = [
  'Поломка / износ инструмента',
  'Наладка и привязка',
  'Ожидание заготовки',
  'Плановое техобслуживание',
  'Сбой управляющей программы (УП)',
  'Перегрев шпинделя',
  'Отсутствие оператора',
];