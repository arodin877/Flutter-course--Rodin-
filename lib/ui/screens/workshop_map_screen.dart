import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/machines_bloc.dart';
import '../../bloc/machines_event.dart';
import '../../bloc/machines_state.dart';
import '../../domain/entities/machine.dart';
import '../widgets/line_chart_card.dart';

class WorkshopMapScreen extends StatefulWidget {
  const WorkshopMapScreen({super.key});

  @override
  State<WorkshopMapScreen> createState() => _WorkshopMapScreenState();
}

class _WorkshopMapScreenState extends State<WorkshopMapScreen> {
  String _activeMenu = 'Карта цеха';
  String? _selectedMachineId;
  bool _workshopExpanded = true;
  bool _reportsExpanded = true;

  static const _workColor = Color(0xFF10B981);
  static const _idleColor = Color(0xFFF59E0B);
  static const _maintColor = Color(0xFF0066B3);

  static const _reportSubItems = [
    'Динамическая аналитика',
    'Статические отчёты',
    'Производственные КПЭ',
    'Сводный анализ',
  ];

  Machine? _getSelectedMachine(List<Machine> machines) {
    if (machines.isEmpty) return null;
    if (_selectedMachineId != null) {
      for (final m in machines) {
        if (m.id == _selectedMachineId) return m;
      }
    }
    return machines.first;
  }

  Map<String, String> _getTechSpecs(String machineId) {
    switch (machineId) {
      case '1':
        return {
          'Модель': 'DMG MORI CMX 600 V',
          'Тип': 'Вертикально-фрезерный (3 оси)',
          'Инв. номер': 'ИНВ-00142',
          'Год выпуска': '2022',
          'Макс. обороты': '12 000 об/мин',
          'Мощность шпинделя': '13 кВт',
          'Рабочая зона (X×Y×Z)': '600 × 560 × 510 мм',
          'Точность': '±0.005 мм',
          'Магазин инструментов': '30 позиций (SK40)',
        };
      case '2':
        return {
          'Модель': 'HAAS ST-20Y',
          'Тип': 'Токарно-фрезерный ЧПУ',
          'Инв. номер': 'ИНВ-00185',
          'Год выпуска': '2021',
          'Макс. обороты': '4 000 об/мин',
          'Мощность шпинделя': '14.9 кВт',
          'Макс. диаметр обработки': 'Ø 298 × 572 мм',
          'Точность': '±0.004 мм',
          'Револьверная головка': '12 позиций (VDI40)',
        };
      case '3':
        return {
          'Модель': 'DMG MORI DMU 50',
          'Тип': '5-осевой обрабатывающий центр',
          'Инв. номер': 'ИНВ-00210',
          'Год выпуска': '2023',
          'Макс. обороты': '15 000 об/мин',
          'Мощность шпинделя': '25 кВт',
          'Рабочая зона (X×Y×Z)': '500 × 450 × 400 мм',
          'Точность': '±0.003 мм',
          'Магазин инструментов': '60 позиций (HSK-A63)',
        };
      case '4':
        return {
          'Модель': 'STUDER S33',
          'Тип': 'Круглошлифовальный ЧПУ',
          'Инв. номер': 'ИНВ-00119',
          'Год выпуска': '2020',
          'Макс. скорость круга': '50 м/с',
          'Мощность привода': '11.5 кВт',
          'РМЦ / Высота центров': '1000 / 175 мм',
          'Точность': '±0.001 мм',
          'Охлаждение': 'СОЖ высокого давления',
        };
      default:
        return {
          'Модель': 'MAZAK VCN-530C',
          'Тип': 'Вертикально-фрезерный (3 оси)',
          'Инв. номер': 'ИНВ-00244',
          'Год выпуска': '2022',
          'Макс. обороты': '12 000 об/мин',
          'Мощность шпинделя': '18.5 кВт',
          'Рабочая зона (X×Y×Z)': '1050 × 530 × 510 мм',
          'Точность': '±0.005 мм',
          'Магазин инструментов': '30 позиций (BT40)',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 700;

    return BlocBuilder<MachinesBloc, MachinesState>(
      builder: (context, state) {
        final machines = state is MachinesLoaded ? state.machines : <Machine>[];
        final selectedMachine = _getSelectedMachine(machines);
        final alertsCount = machines
            .where((m) =>
                m.status == MachineStatus.alert ||
                m.status == MachineStatus.warning)
            .length;

        return Scaffold(
          backgroundColor: const Color(0xFFEEF2F5),
          drawer: isMobile
              ? Drawer(
                  width: 250,
                  child: _buildSidebar(
                    alertsCount,
                    machines,
                    selectedMachine,
                    closeDrawerOnSelect: true,
                  ),
                )
              : null,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            shape: const Border(
              bottom: BorderSide(color: Color(0xFFCBD5E1)),
            ),
            iconTheme: const IconThemeData(color: Color(0xFF1B365D)),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    _activeMenu.isEmpty ? 'АксиОМА Контрол' : _activeMenu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B365D),
                    ),
                  ),
                ),
                if (selectedMachine != null) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2F5),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: selectedMachine.statusColor,
                        ),
                      ),
                      child: Text(
                        selectedMachine.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B365D),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Загрузить 5 станков в Firestore',
                icon: const Icon(
                  Icons.cloud_upload_outlined,
                  color: Color(0xFF0066B3),
                ),
                onPressed: () {
                  context.read<MachinesBloc>().add(SeedDemoMachinesEvent());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('5 станков загружены в Firebase'),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Row(
            children: [
              if (!isMobile)
                _buildSidebar(
                  alertsCount,
                  machines,
                  selectedMachine,
                  closeDrawerOnSelect: false,
                ),
              Expanded(
                child: _buildBody(
                  context,
                  state,
                  selectedMachine,
                  isMobile: isMobile,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSidebar(
    int alertsCount,
    List<Machine> machines,
    Machine? selectedMachine, {
    required bool closeDrawerOnSelect,
  }) {
    final isWorkshopActive = _activeMenu == 'Карта цеха';
    final effectiveId = selectedMachine?.id;

    void selectMenu(String title) {
      setState(() => _activeMenu = title);
      if (closeDrawerOnSelect) {
        Navigator.of(context).maybePop();
      }
    }

    return Container(
      width: 245,
      color: const Color(0xFF1B2A38),
      child: Column(
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            color: const Color(0xFF13202C),
            child: const Row(
              children: [
                Icon(
                  Icons.precision_manufacturing,
                  color: Color(0xFF38BDF8),
                  size: 22,
                ),
                SizedBox(width: 10),
                Text(
                  'АксиОМА Контрол',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 6),
              children: [
                Material(
                  color: isWorkshopActive
                      ? const Color(0xFF0066B3)
                      : Colors.transparent,
                  child: InkWell(
                    onTap: () => setState(() {
                      _activeMenu = 'Карта цеха';
                      _workshopExpanded = !_workshopExpanded;
                    }),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 16,
                            color: isWorkshopActive
                                ? Colors.white
                                : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Карта цеха',
                              style: TextStyle(
                                fontSize: 13,
                                color: isWorkshopActive
                                    ? Colors.white
                                    : const Color(0xFFCBD5E1),
                                fontWeight: isWorkshopActive
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          Icon(
                            _workshopExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 16,
                            color: isWorkshopActive
                                ? Colors.white
                                : const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_workshopExpanded)
                  Container(
                    color: const Color(0xFF13202C),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: machines.map((m) {
                        final isSelected = effectiveId == m.id;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 1,
                          ),
                          child: Material(
                            color: isSelected
                                ? const Color(0xFF0066B3).withValues(alpha: 0.35)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(4),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(4),
                              onTap: () {
                                setState(() {
                                  _selectedMachineId = m.id;
                                  if (_activeMenu.isEmpty) {
                                    _activeMenu = 'Карта цеха';
                                  }
                                });
                                if (closeDrawerOnSelect) {
                                  Navigator.of(context).maybePop();
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 20,
                                  right: 10,
                                  top: 8,
                                  bottom: 8,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        m.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFFCBD5E1),
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: Color(0xFF38BDF8),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                _buildMenuItem(
                  Icons.notifications_none,
                  'Управление событиями',
                  badgeCount: alertsCount,
                  onTap: () => selectMenu('Управление событиями'),
                ),
                InkWell(
                  onTap: () =>
                      setState(() => _reportsExpanded = !_reportsExpanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.insert_chart_outlined,
                          size: 16,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Отчёты',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          _reportsExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 16,
                          color: const Color(0xFF94A3B8),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_reportsExpanded)
                  Container(
                    color: const Color(0xFF13202C),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: _reportSubItems
                          .map((item) => _buildSubItem(item, selectMenu))
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title, {
    int badgeCount = 0,
    required VoidCallback onTap,
  }) {
    final selected = _activeMenu == title;
    return Material(
      color: selected ? const Color(0xFF0066B3) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : const Color(0xFF94A3B8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? Colors.white : const Color(0xFFCBD5E1),
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              if (badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubItem(String title, ValueChanged<String> onSelect) {
    final selected = _activeMenu == title;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: Material(
        color: selected ? const Color(0xFF0066B3) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () => onSelect(title),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              left: 28,
              right: 10,
              top: 8,
              bottom: 8,
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: selected ? Colors.white : const Color(0xFFCBD5E1),
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MachinesState state,
    Machine? selectedMachine, {
    required bool isMobile,
  }) {
    if (state is MachinesLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is MachinesError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFD32F2F)),
          ),
        ),
      );
    }
    if (state is MachinesLoaded) {
      if (state.machines.isEmpty) {
        return Center(
          child: ElevatedButton.icon(
            onPressed: () =>
                context.read<MachinesBloc>().add(SeedDemoMachinesEvent()),
            icon: const Icon(Icons.cloud_upload),
            label: const Text('Создать 5 станков в Firestore'),
          ),
        );
      }

      if (_activeMenu == 'Карта цеха') {
        if (selectedMachine == null) {
          return _buildPlaceholder(
            Icons.precision_manufacturing_outlined,
            'Выберите станок',
            'Откройте меню и выберите нужный станок',
          );
        }
        return _buildMachinePassportView(selectedMachine, isMobile: isMobile);
      }

      if (_activeMenu == 'Управление событиями') {
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: state.machines.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final m = state.machines[index];
            return ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: m.statusColor.withValues(alpha: 0.6)),
              ),
              leading: CircleAvatar(
                backgroundColor: m.statusColor.withValues(alpha: 0.15),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: m.statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                m.name,
                style: const TextStyle(
                  color: Color(0xFF1B365D),
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                m.alertMessage ?? m.idleReason ?? 'УП: ${m.program}',
                style: const TextStyle(color: Color(0xFF475569)),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: Color(0xFF64748B),
              ),
              onTap: () => setState(() {
                _selectedMachineId = m.id;
                _reportsExpanded = true;
                _activeMenu = 'Производственные КПЭ';
              }),
            );
          },
        );
      }

      if (_reportSubItems.contains(_activeMenu)) {
        if (selectedMachine == null) {
          return _buildPlaceholder(
            Icons.info_outline,
            'Станок не выбран',
            'Сначала выберите станок в разделе «Карта цеха»',
          );
        }

        switch (_activeMenu) {
          case 'Производственные КПЭ':
            return _buildWeeklyKpiView(selectedMachine, isMobile: isMobile);
          case 'Динамическая аналитика':
            return _buildDynamicAnalyticsView(selectedMachine);
          case 'Статические отчёты':
            return _buildStaticReportView(selectedMachine);
          case 'Сводный анализ':
            return _buildSummaryAnalysisView(
              selectedMachine,
              isMobile: isMobile,
            );
          default:
            return _buildPlaceholder(
              Icons.insert_chart_outlined,
              '$_activeMenu · ${selectedMachine.name}',
              'Отчёт для станка «${selectedMachine.name}» (${selectedMachine.controller})',
            );
        }
      }

      return const SizedBox.shrink();
    }
    return const SizedBox.shrink();
  }

  Widget _buildPlaceholder(
    IconData icon,
    String title,
    String subtitle, {
    Color iconColor = const Color(0xFF94A3B8),
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: iconColor),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B365D),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMachinePassportView(Machine m, {required bool isMobile}) {
    final specs = _getTechSpecs(m.id);
    final lastTemp = m.temperatureData.isNotEmpty
        ? m.temperatureData.last.toStringAsFixed(0)
        : '0';
    final lastSpeed =
        m.speedData.isNotEmpty ? m.speedData.last.toStringAsFixed(0) : '0';
    final lastLoad =
        m.loadData.isNotEmpty ? m.loadData.last.toStringAsFixed(0) : '0';

    final photoCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        children: [
          Text(
            specs['Модель'] ?? m.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B365D),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: isMobile ? 210 : null,
            child: isMobile
                ? _buildMachinePhoto(m)
                : Expanded(child: _buildMachinePhoto(m)),
          ),
        ],
      ),
    );

    final techCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Технические характеристики',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B365D),
            ),
          ),
          const Divider(height: 20, color: Color(0xFFE2E8F0)),
          if (isMobile) ...[
            _specRow('Стойка ЧПУ', m.controller),
            ...specs.entries.map((e) => _specRow(e.key, e.value)),
          ] else
            Expanded(
              child: ListView(
                children: [
                  _specRow('Стойка ЧПУ', m.controller),
                  ...specs.entries.map((e) => _specRow(e.key, e.value)),
                ],
              ),
            ),
        ],
      ),
    );

    final paramsCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Текущие параметры',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B365D),
            ),
          ),
          const Divider(height: 20, color: Color(0xFFE2E8F0)),
          if (isMobile)
            ..._buildCurrentParamRows(m, lastTemp, lastSpeed, lastLoad)
          else
            Expanded(
              child: ListView(
                children: _buildCurrentParamRows(
                  m,
                  lastTemp,
                  lastSpeed,
                  lastLoad,
                ),
              ),
            ),
        ],
      ),
    );

    if (isMobile) {
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildMachineStatusBanner(m),
          const SizedBox(height: 12),
          photoCard,
          const SizedBox(height: 12),
          techCard,
          const SizedBox(height: 12),
          paramsCard,
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMachineStatusBanner(m),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 4, child: techCard),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: photoCard),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: paramsCard),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMachinePhoto(Machine m) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        color: const Color(0xFFF8FAFC),
        child: Image.asset(
          'assets/images/${m.id}.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.precision_manufacturing,
                  size: 84,
                  color: const Color(0xFF1B365D).withValues(alpha: 0.25),
                ),
                const SizedBox(height: 10),
                Text(
                  'Фото: ${m.name}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Добавьте assets/images/${m.id}.png',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildCurrentParamRows(
    Machine m,
    String lastTemp,
    String lastSpeed,
    String lastLoad,
  ) {
    return [
      _specRow('Статус', m.statusText, valueColor: m.statusColor),
      _specRow('Операция', m.operation),
      _specRow('Управляющая программа', m.program),
      _specRow('Режим работы', m.mode),
      _specRow('Температура шпинделя', '$lastTemp °C'),
      _specRow('Скорость подачи', '$lastSpeed мм/мин'),
      _specRow('Нагрузка шпинделя', '$lastLoad %'),
      _specRow('Коррекция подачи (F)', '${m.feedOverride} %'),
      _specRow('Коррекция шпинделя (S)', '${m.spindleOverride} %'),
      _specRow('Выпуск за смену', '${m.partsCount} шт.'),
      if (m.alertMessage != null)
        _specRow(
          'Предупреждение',
          m.alertMessage!,
          valueColor: const Color(0xFFD32F2F),
        ),
      if (m.idleReason != null)
        _specRow(
          'Причина простоя',
          m.idleReason!,
          valueColor: const Color(0xFFD97706),
        ),
    ];
  }

  Widget _specRow(String label, String value, {Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: valueColor ?? const Color(0xFF1B365D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyKpiView(Machine m, {required bool isMobile}) {
    final totalWork = m.weeklyStats.fold<double>(0, (s, d) => s + d.workHours);
    final totalIdle = m.weeklyStats.fold<double>(0, (s, d) => s + d.idleHours);
    final totalMaint =
        m.weeklyStats.fold<double>(0, (s, d) => s + d.maintenanceHours);
    final totalAll = totalWork + totalIdle + totalMaint;
    final workPct = totalAll > 0 ? (totalWork / totalAll) * 100 : 0.0;

    final headerBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 6,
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
          spacing: 16,
          runSpacing: 8,
          children: [
            _legendItem('Работа', totalWork, _workColor),
            _legendItem('Простой', totalIdle, _idleColor),
            _legendItem('Обслуживание', totalMaint, _maintColor),
          ],
        ),
        const Divider(height: 24, color: Color(0xFFE2E8F0)),
      ],
    );

    if (isMobile) {
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildMachineStatusBanner(m),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headerBlock,
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: m.weeklyStats.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (_, i) => _buildDayPieCard(m.weeklyStats[i]),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMachineStatusBanner(m),
          const SizedBox(height: 16),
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
                  headerBlock,
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < m.weeklyStats.length; i++) ...[
                          Expanded(child: _buildDayPieCard(m.weeklyStats[i])),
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
    );
  }

  Widget _buildDynamicAnalyticsView(Machine m) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _buildMachineStatusBanner(m),
        const SizedBox(height: 14),
        LineChartCard(
          title: 'Температура шпинделя',
          unit: '°C',
          data: m.temperatureData,
          lineColor: const Color(0xFFEF4444),
          minY: 20,
          maxY: 90,
        ),
        const SizedBox(height: 12),
        LineChartCard(
          title: 'Скорость подачи',
          unit: 'мм/мин',
          data: m.speedData,
          lineColor: const Color(0xFF0066B3),
          minY: 0,
          maxY: 1600,
        ),
        const SizedBox(height: 12),
        LineChartCard(
          title: 'Нагрузка шпинделя',
          unit: '%',
          data: m.loadData,
          lineColor: const Color(0xFF10B981),
          minY: 0,
          maxY: 100,
        ),
      ],
    );
  }

  Widget _buildStaticReportView(Machine m) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMachineStatusBanner(m),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columnSpacing: 18,
                    headingRowColor:
                        WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                    columns: const [
                      DataColumn(label: Text('День')),
                      DataColumn(label: Text('Работа (ч)')),
                      DataColumn(label: Text('Простой (ч)')),
                      DataColumn(label: Text('ТО (ч)')),
                      DataColumn(label: Text('Загрузка')),
                    ],
                    rows: m.weeklyStats.map((d) {
                      final pct = d.totalHours > 0
                          ? (d.workHours / d.totalHours) * 100
                          : 0.0;
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              d.day,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          DataCell(Text(d.workHours.toStringAsFixed(1))),
                          DataCell(Text(d.idleHours.toStringAsFixed(1))),
                          DataCell(Text(d.maintenanceHours.toStringAsFixed(1))),
                          DataCell(
                            Text(
                              '${pct.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _workColor,
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryAnalysisView(Machine m, {required bool isMobile}) {
    double avg(List<double> list) =>
        list.isEmpty ? 0 : list.reduce((a, b) => a + b) / list.length;
    double maxVal(List<double> list) =>
        list.isEmpty ? 0 : list.reduce(math.max);

    final cards = [
      _metricCard(
        'Температура шпинделя',
        'Средняя: ${avg(m.temperatureData).toStringAsFixed(1)} °C',
        'Макс: ${maxVal(m.temperatureData).toStringAsFixed(0)} °C',
      ),
      _metricCard(
        'Скорость подачи',
        'Средняя: ${avg(m.speedData).toStringAsFixed(0)} мм/мин',
        'Макс: ${maxVal(m.speedData).toStringAsFixed(0)} мм/мин',
      ),
      _metricCard(
        'Нагрузка шпинделя',
        'Средняя: ${avg(m.loadData).toStringAsFixed(1)} %',
        'Макс: ${maxVal(m.loadData).toStringAsFixed(0)} %',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _buildMachineStatusBanner(m),
        const SizedBox(height: 14),
        if (isMobile)
          ...cards.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: c,
            ),
          )
        else
          Row(
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i < cards.length - 1) const SizedBox(width: 12),
              ],
            ],
          ),
      ],
    );
  }

  Widget _metricCard(String title, String line1, String line2) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B365D),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            line1,
            style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 4),
          Text(
            line2,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildMachineStatusBanner(Machine m) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: m.statusColor, width: 1.5),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${m.name} (${m.controller})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B365D),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'УП: ${m.program} · Режим: ${m.mode} · Выпуск: ${m.partsCount} шт.',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
          Text(
            m.statusText,
            style: TextStyle(
              color: m.statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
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
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B365D),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size =
                      math.min(constraints.maxWidth, constraints.maxHeight);
                  final stroke = (size * 0.14).clamp(8.0, 20.0);
                  final fontSize = (size * 0.18).clamp(12.0, 24.0);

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
                  fontSize: 12,
                  color: Color(0xFF475569),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'ТО: ${stat.maintenanceHours.toStringAsFixed(0)}ч',
                style: const TextStyle(
                  fontSize: 12,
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
      (work, _WorkshopMapScreenState._workColor),
      (idle, _WorkshopMapScreenState._idleColor),
      (maintenance, _WorkshopMapScreenState._maintColor),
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