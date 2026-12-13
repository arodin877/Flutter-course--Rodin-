import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/machines_bloc.dart';
import '../../bloc/machines_state.dart';
import '../../domain/entities/machine.dart';

class MachineDetailsScreen extends StatelessWidget {
  final String machineId;

  const MachineDetailsScreen({super.key, required this.machineId});

  static const _workColor = Color(0xFF10B981);
  static const _idleColor = Color(0xFFF59E0B);
  static const _maintColor = Color(0xFF0066B3);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MachinesBloc, MachinesState>(
      builder: (context, state) {
        if (state is! MachinesLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final m = state.machines.firstWhere((e) => e.id == machineId);

        final totalWork =
            m.weeklyStats.fold<double>(0, (s, d) => s + d.workHours);
        final totalIdle =
            m.weeklyStats.fold<double>(0, (s, d) => s + d.idleHours);
        final totalMaint =
            m.weeklyStats.fold<double>(0, (s, d) => s + d.maintenanceHours);
        final totalAll = totalWork + totalIdle + totalMaint;
        final workPct = totalAll > 0 ? (totalWork / totalAll) * 100 : 0.0;

        return Scaffold(
          backgroundColor: const Color(0xFFEEF2F5),
          appBar: AppBar(
            title: Text(
              '${m.id} · ${m.name}',
              style: const TextStyle(
                color: Color(0xFF1B365D),
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1B365D),
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: const Color(0xFFCBD5E1)),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Карточка текущего состояния станка
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: m.statusColor, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Стойка: ${m.controller}',
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            m.statusText,
                            style: TextStyle(
                              color: m.statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'УП: ${m.program} · Режим: ${m.mode}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B365D),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Коррекции: F:${m.feedOverride}%  S:${m.spindleOverride}%  |  Выпуск: ${m.partsCount} шт.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (m.alertMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          '⚠ ${m.alertMessage}',
                          style: const TextStyle(
                            color: Color(0xFFD32F2F),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (m.idleReason != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Причина простоя: ${m.idleReason}',
                          style: const TextStyle(
                            color: Color(0xFFD97706),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Блок на всё оставшееся пространство экрана
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Общая работа станка за неделю',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1B365D),
                              ),
                            ),
                            Text(
                              'Загрузка: ${workPct.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _workColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 20,
                          runSpacing: 8,
                          children: [
                            _legendItem('Работа', totalWork, _workColor),
                            _legendItem('Простой', totalIdle, _idleColor),
                            _legendItem('Обслуживание', totalMaint, _maintColor),
                          ],
                        ),

                        const Divider(height: 28, color: Color(0xFFE2E8F0)),

                        // 7 круговых диаграмм растянуты на всю ширину и высоту
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (int i = 0; i < m.weeklyStats.length; i++) ...[
                                Expanded(
                                  child: _buildDayPieCard(m.weeklyStats[i]),
                                ),
                                if (i < m.weeklyStats.length - 1)
                                  const SizedBox(width: 12),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _legendItem(String label, double hours, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: ${hours.toStringAsFixed(1)} ч',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
      ],
    );
  }

  Widget _buildDayPieCard(DailyStats stat) {
    final pct =
        stat.totalHours > 0 ? (stat.workHours / stat.totalHours) * 100 : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            stat.day,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B365D),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size =
                      math.min(constraints.maxWidth, constraints.maxHeight);
                  final stroke = (size * 0.14).clamp(10.0, 22.0);
                  final fontSize = (size * 0.18).clamp(14.0, 26.0);

                  return Center(
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: CustomPaint(
                        painter: _DayPiePainter(
                          work: stat.workHours,
                          idle: stat.idleHours,
                          maintenance: stat.maintenanceHours,
                          strokeWidth: stroke,
                        ),
                        child: Center(
                          child: Text(
                            '${pct.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: fontSize,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1B365D),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Column(
            children: [
              Text(
                'Р: ${stat.workHours.toStringAsFixed(0)}ч · П: ${stat.idleHours.toStringAsFixed(0)}ч',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF475569),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'ТО: ${stat.maintenanceHours.toStringAsFixed(0)}ч',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _maintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayPiePainter extends CustomPainter {
  final double work;
  final double idle;
  final double maintenance;
  final double strokeWidth;

  _DayPiePainter({
    required this.work,
    required this.idle,
    required this.maintenance,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = work + idle + maintenance;
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - (strokeWidth / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final segments = [
      (work, MachineDetailsScreen._workColor),
      (idle, MachineDetailsScreen._idleColor),
      (maintenance, MachineDetailsScreen._maintColor),
    ];

    double startAngle = -math.pi / 2;
    for (final seg in segments) {
      if (seg.$1 <= 0) continue;
      final sweep = (seg.$1 / total) * 2 * math.pi;
      final paint = Paint()
        ..color = seg.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DayPiePainter oldDelegate) =>
      oldDelegate.work != work ||
      oldDelegate.idle != idle ||
      oldDelegate.maintenance != maintenance ||
      oldDelegate.strokeWidth != strokeWidth;
}