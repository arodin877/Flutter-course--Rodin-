import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/entities/machine.dart';

class MachinesRepository {
  final FirebaseFirestore _firestore;

  MachinesRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  late final _collection = _firestore.collection('machines');

  Stream<List<Machine>> watchMachines() {
    return _collection
        .orderBy(FieldPath.documentId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Machine.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> reportDowntime(String machineId, String reason) {
    return _collection.doc(machineId).update({
      'status': MachineStatus.idle.name,
      'idleReason': reason,
      'alertMessage': null,
      'mode': 'JOG',
    });
  }

  Future<void> seedDemoMachines() async {
    final demo = [
      const Machine(
        id: '1',
        name: 'DMG MORI CMX 600 V',
        controller: 'Fanuc 0i-MF',
        operation: 'Черновая обработка',
        program: 'O02.100.250',
        mode: 'AUTO',
        feedOverride: 100,
        spindleOverride: 100,
        partsCount: 14,
        status: MachineStatus.working,
        temperatureData: [42, 44, 45, 46, 46, 47, 46, 47],
        speedData: [1200, 1250, 1250, 1240, 1250, 1260, 1250, 1250],
        loadData: [55, 58, 60, 59, 61, 60, 58, 59],
        weeklyStats: [
          DailyStats(day: 'Пн', workHours: 18, idleHours: 4, maintenanceHours: 2),
          DailyStats(day: 'Вт', workHours: 19, idleHours: 3, maintenanceHours: 2),
          DailyStats(day: 'Ср', workHours: 17, idleHours: 5, maintenanceHours: 2),
          DailyStats(day: 'Чт', workHours: 20, idleHours: 2.5, maintenanceHours: 1.5),
          DailyStats(day: 'Пт', workHours: 18.5, idleHours: 4, maintenanceHours: 1.5),
          DailyStats(day: 'Сб', workHours: 14, idleHours: 8, maintenanceHours: 2),
          DailyStats(day: 'Вс', workHours: 10, idleHours: 12, maintenanceHours: 2),
        ],
      ),
      const Machine(
        id: '2',
        name: 'HAAS ST-20Y',
        controller: 'Sinumerik 828D',
        operation: 'Чистовая обработка',
        program: 'O0119_VAL',
        mode: 'AUTO',
        feedOverride: 100,
        spindleOverride: 100,
        partsCount: 34,
        status: MachineStatus.working,
        temperatureData: [38, 39, 40, 40, 41, 41, 40, 41],
        speedData: [800, 820, 810, 820, 820, 815, 820, 820],
        loadData: [35, 36, 38, 37, 36, 38, 37, 37],
        weeklyStats: [
          DailyStats(day: 'Пн', workHours: 20, idleHours: 3, maintenanceHours: 1),
          DailyStats(day: 'Вт', workHours: 21, idleHours: 2, maintenanceHours: 1),
          DailyStats(day: 'Ср', workHours: 19, idleHours: 3.5, maintenanceHours: 1.5),
          DailyStats(day: 'Чт', workHours: 20, idleHours: 2, maintenanceHours: 2),
          DailyStats(day: 'Пт', workHours: 18, idleHours: 4, maintenanceHours: 2),
          DailyStats(day: 'Сб', workHours: 16, idleHours: 6, maintenanceHours: 2),
          DailyStats(day: 'Вс', workHours: 12, idleHours: 10, maintenanceHours: 2),
        ],
      ),
      const Machine(
        id: '3',
        name: 'DMG MORI DMU 50',
        controller: 'Sinumerik 840D',
        operation: 'Черновая обработка',
        program: 'PROG001.txt',
        mode: 'AUTO',
        feedOverride: 75,
        spindleOverride: 110,
        partsCount: 8,
        status: MachineStatus.alert,
        alertMessage: 'Рост температуры (78°C) при падении скорости подачи!',
        temperatureData: [48, 52, 57, 63, 68, 72, 75, 78],
        speedData: [1500, 1480, 1400, 1300, 1150, 1050, 950, 900],
        loadData: [62, 68, 74, 81, 86, 91, 94, 96],
        weeklyStats: [
          DailyStats(day: 'Пн', workHours: 15, idleHours: 6, maintenanceHours: 3),
          DailyStats(day: 'Вт', workHours: 14, idleHours: 7, maintenanceHours: 3),
          DailyStats(day: 'Ср', workHours: 11, idleHours: 9, maintenanceHours: 4),
          DailyStats(day: 'Чт', workHours: 10, idleHours: 10, maintenanceHours: 4),
          DailyStats(day: 'Пт', workHours: 9, idleHours: 11, maintenanceHours: 4),
          DailyStats(day: 'Сб', workHours: 8, idleHours: 12, maintenanceHours: 4),
          DailyStats(day: 'Вс', workHours: 6, idleHours: 15, maintenanceHours: 3),
        ],
      ),
      const Machine(
        id: '4',
        name: 'STUDER S33',
        controller: 'Fanuc 31i',
        operation: 'Чистовая обработка',
        program: 'O0643_GRIND',
        mode: 'AUTO',
        feedOverride: 90,
        spindleOverride: 100,
        partsCount: 40,
        status: MachineStatus.warning,
        alertMessage: 'Повышенная нагрузка на шпиндель (82%)',
        temperatureData: [45, 47, 49, 51, 53, 55, 56, 58],
        speedData: [600, 600, 610, 605, 600, 590, 585, 580],
        loadData: [60, 64, 68, 71, 75, 78, 80, 82],
        weeklyStats: [
          DailyStats(day: 'Пн', workHours: 16, idleHours: 5, maintenanceHours: 3),
          DailyStats(day: 'Вт', workHours: 17, idleHours: 4.5, maintenanceHours: 2.5),
          DailyStats(day: 'Ср', workHours: 16.5, idleHours: 5, maintenanceHours: 2.5),
          DailyStats(day: 'Чт', workHours: 15, idleHours: 6, maintenanceHours: 3),
          DailyStats(day: 'Пт', workHours: 14, idleHours: 7, maintenanceHours: 3),
          DailyStats(day: 'Сб', workHours: 11, idleHours: 10, maintenanceHours: 3),
          DailyStats(day: 'Вс', workHours: 9, idleHours: 12, maintenanceHours: 3),
        ],
      ),
      const Machine(
        id: '5',
        name: 'MAZAK VCN-530C',
        controller: 'Fanuc 0i-MF',
        operation: 'Остановлен',
        program: 'O04449',
        mode: 'JOG',
        feedOverride: 0,
        spindleOverride: 100,
        partsCount: 13,
        status: MachineStatus.idle,
        idleReason: 'Наладка и привязка',
        temperatureData: [46, 44, 41, 38, 35, 33, 31, 30],
        speedData: [1100, 900, 0, 0, 0, 0, 0, 0],
        loadData: [50, 30, 0, 0, 0, 0, 0, 0],
        weeklyStats: [
          DailyStats(day: 'Пн', workHours: 12, idleHours: 9, maintenanceHours: 3),
          DailyStats(day: 'Вт', workHours: 14, idleHours: 8, maintenanceHours: 2),
          DailyStats(day: 'Ср', workHours: 10, idleHours: 11, maintenanceHours: 3),
          DailyStats(day: 'Чт', workHours: 8, idleHours: 13, maintenanceHours: 3),
          DailyStats(day: 'Пт', workHours: 6, idleHours: 15, maintenanceHours: 3),
          DailyStats(day: 'Сб', workHours: 4, idleHours: 18, maintenanceHours: 2),
          DailyStats(day: 'Вс', workHours: 0, idleHours: 22, maintenanceHours: 2),
        ],
      ),
    ];

    final batch = _firestore.batch();
    for (final m in demo) {
      batch.set(_collection.doc(m.id), m.toMap());
    }
    await batch.commit();
  }
}