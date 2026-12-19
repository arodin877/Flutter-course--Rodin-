import 'package:flutter/material.dart';

enum MachineStatus { working, warning, alert, idle }

class DailyStats {
  final String day;
  final double workHours;
  final double idleHours;
  final double maintenanceHours;

  const DailyStats({
    required this.day,
    required this.workHours,
    required this.idleHours,
    required this.maintenanceHours,
  });

  double get totalHours => workHours + idleHours + maintenanceHours;

  factory DailyStats.fromMap(Map<String, dynamic> map) {
    return DailyStats(
      day: map['day'] ?? '',
      workHours: (map['workHours'] ?? 0).toDouble(),
      idleHours: (map['idleHours'] ?? 0).toDouble(),
      maintenanceHours: (map['maintenanceHours'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'workHours': workHours,
      'idleHours': idleHours,
      'maintenanceHours': maintenanceHours,
    };
  }
}

class Machine {
  final String id;
  final String name;
  final String controller;
  final String operation;
  final String program;
  final String mode;
  final int feedOverride;
  final int spindleOverride;
  final int partsCount;
  final MachineStatus status;
  final String? alertMessage;
  final String? idleReason;
  final List<double> temperatureData;
  final List<double> speedData;
  final List<double> loadData;
  final List<DailyStats> weeklyStats;

  const Machine({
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
    required this.weeklyStats,
  });

  factory Machine.fromMap(String docId, Map<String, dynamic> data) {
    return Machine(
      id: docId,
      name: data['name'] ?? 'Станок',
      controller: data['controller'] ?? 'ЧПУ',
      operation: data['operation'] ?? '-',
      program: data['program'] ?? 'O0000',
      mode: data['mode'] ?? 'AUTO',
      feedOverride: (data['feedOverride'] ?? 100) as int,
      spindleOverride: (data['spindleOverride'] ?? 100) as int,
      partsCount: (data['partsCount'] ?? 0) as int,
      status: MachineStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MachineStatus.idle,
      ),
      alertMessage: data['alertMessage'],
      idleReason: data['idleReason'],
      temperatureData: _toDoubleList(data['temperatureData']),
      speedData: _toDoubleList(data['speedData']),
      loadData: _toDoubleList(data['loadData']),
      weeklyStats: _toWeeklyStats(data['weeklyStats'], docId),
    );
  }

  Map<String, dynamic> toMap() {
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
      'weeklyStats': weeklyStats.map((e) => e.toMap()).toList(),
    };
  }

  static List<double> _toDoubleList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => (e as num).toDouble()).toList();
    }
    return [0, 0];
  }

  static List<DailyStats> _toWeeklyStats(dynamic raw, String docId) {
    if (raw is List && raw.isNotEmpty) {
      return raw
          .map((e) => DailyStats.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    switch (docId) {
      case '1':
        return const [
          DailyStats(day: 'Пн', workHours: 18, idleHours: 4, maintenanceHours: 2),
          DailyStats(day: 'Вт', workHours: 19, idleHours: 3, maintenanceHours: 2),
          DailyStats(day: 'Ср', workHours: 17, idleHours: 5, maintenanceHours: 2),
          DailyStats(day: 'Чт', workHours: 20, idleHours: 2.5, maintenanceHours: 1.5),
          DailyStats(day: 'Пт', workHours: 18.5, idleHours: 4, maintenanceHours: 1.5),
          DailyStats(day: 'Сб', workHours: 14, idleHours: 8, maintenanceHours: 2),
          DailyStats(day: 'Вс', workHours: 10, idleHours: 12, maintenanceHours: 2),
        ];
      case '2':
        return const [
          DailyStats(day: 'Пн', workHours: 20, idleHours: 3, maintenanceHours: 1),
          DailyStats(day: 'Вт', workHours: 21, idleHours: 2, maintenanceHours: 1),
          DailyStats(day: 'Ср', workHours: 19, idleHours: 3.5, maintenanceHours: 1.5),
          DailyStats(day: 'Чт', workHours: 20, idleHours: 2, maintenanceHours: 2),
          DailyStats(day: 'Пт', workHours: 18, idleHours: 4, maintenanceHours: 2),
          DailyStats(day: 'Сб', workHours: 16, idleHours: 6, maintenanceHours: 2),
          DailyStats(day: 'Вс', workHours: 12, idleHours: 10, maintenanceHours: 2),
        ];
      case '3':
        return const [
          DailyStats(day: 'Пн', workHours: 15, idleHours: 6, maintenanceHours: 3),
          DailyStats(day: 'Вт', workHours: 14, idleHours: 7, maintenanceHours: 3),
          DailyStats(day: 'Ср', workHours: 11, idleHours: 9, maintenanceHours: 4),
          DailyStats(day: 'Чт', workHours: 10, idleHours: 10, maintenanceHours: 4),
          DailyStats(day: 'Пт', workHours: 9, idleHours: 11, maintenanceHours: 4),
          DailyStats(day: 'Сб', workHours: 8, idleHours: 12, maintenanceHours: 4),
          DailyStats(day: 'Вс', workHours: 6, idleHours: 15, maintenanceHours: 3),
        ];
      case '4':
        return const [
          DailyStats(day: 'Пн', workHours: 16, idleHours: 5, maintenanceHours: 3),
          DailyStats(day: 'Вт', workHours: 17, idleHours: 4.5, maintenanceHours: 2.5),
          DailyStats(day: 'Ср', workHours: 16.5, idleHours: 5, maintenanceHours: 2.5),
          DailyStats(day: 'Чт', workHours: 15, idleHours: 6, maintenanceHours: 3),
          DailyStats(day: 'Пт', workHours: 14, idleHours: 7, maintenanceHours: 3),
          DailyStats(day: 'Сб', workHours: 11, idleHours: 10, maintenanceHours: 3),
          DailyStats(day: 'Вс', workHours: 9, idleHours: 12, maintenanceHours: 3),
        ];
      default:
        return const [
          DailyStats(day: 'Пн', workHours: 12, idleHours: 9, maintenanceHours: 3),
          DailyStats(day: 'Вт', workHours: 14, idleHours: 8, maintenanceHours: 2),
          DailyStats(day: 'Ср', workHours: 10, idleHours: 11, maintenanceHours: 3),
          DailyStats(day: 'Чт', workHours: 8, idleHours: 13, maintenanceHours: 3),
          DailyStats(day: 'Пт', workHours: 6, idleHours: 15, maintenanceHours: 3),
          DailyStats(day: 'Сб', workHours: 4, idleHours: 18, maintenanceHours: 2),
          DailyStats(day: 'Вс', workHours: 0, idleHours: 22, maintenanceHours: 2),
        ];
    }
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