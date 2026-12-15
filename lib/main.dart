import 'package:flutter/gestures.dart' show PointerDeviceKind, PointerExitEvent;
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProcessMonitorApp());
}

class _AppPalette extends ThemeExtension<_AppPalette> {
  const _AppPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.accentSurface,
    required this.muted,
    required this.text,
    required this.grid,
    required this.chart,
    required this.chartFill,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color primary;
  final Color onPrimary;
  final Color accentSurface;
  final Color muted;
  final Color text;
  final Color grid;
  final Color chart;
  final Color chartFill;

  static const dark = _AppPalette(
    background: Color(0xFF0F0F0F),
    surface: Color(0xFF171917),
    border: Color(0xFF303630),
    primary: Color(0xFF5DD62C),
    onPrimary: Color(0xFF10200B),
    accentSurface: Color(0xFF20291D),
    muted: Color(0xFFA1B0A3),
    text: Color(0xFFF2F7F1),
    grid: Color(0xFF303630),
    chart: Color(0xFF5DD62C),
    chartFill: Color(0xFF5DD62C),
  );

  static const light = _AppPalette(
    background: Colors.white,
    surface: Colors.white,
    border: Color(0xFFE0E2FF),
    primary: Color(0xFF525AFF),
    onPrimary: Colors.white,
    accentSurface: Color(0xFFEFF0FF),
    muted: Color(0xFF656A8A),
    text: Color(0xFF1A1A2E),
    grid: Color(0xFFE0E2FF),
    chart: Color(0xFF525AFF),
    chartFill: Color(0xFF525AFF),
  );

  @override
  _AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? primary,
    Color? onPrimary,
    Color? accentSurface,
    Color? muted,
    Color? text,
    Color? grid,
    Color? chart,
    Color? chartFill,
  }) {
    return _AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accentSurface: accentSurface ?? this.accentSurface,
      muted: muted ?? this.muted,
      text: text ?? this.text,
      grid: grid ?? this.grid,
      chart: chart ?? this.chart,
      chartFill: chartFill ?? this.chartFill,
    );
  }

  @override
  _AppPalette lerp(covariant _AppPalette? other, double t) {
    if (other == null) return this;
    return _AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      text: Color.lerp(text, other.text, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      chart: Color.lerp(chart, other.chart, t)!,
      chartFill: Color.lerp(chartFill, other.chartFill, t)!,
    );
  }
}

class ProcessMonitorApp extends StatefulWidget {
  const ProcessMonitorApp({super.key});

  @override
  State<ProcessMonitorApp> createState() => _ProcessMonitorAppState();
}

class _ProcessMonitorAppState extends State<ProcessMonitorApp> {
  bool _lightMode = false;

  ThemeData _themeFor(_AppPalette palette, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      colorScheme: isLight
          ? ColorScheme.light(
              primary: palette.primary,
              onPrimary: palette.onPrimary,
              surface: palette.surface,
              onSurface: palette.text,
              onSurfaceVariant: palette.muted,
              error: const Color(0xFFC81F26),
              onError: Colors.white,
            )
          : ColorScheme.dark(
              primary: palette.primary,
              onPrimary: palette.onPrimary,
              surface: palette.surface,
              onSurface: palette.text,
              onSurfaceVariant: palette.muted,
              error: const Color(0xFFE34242),
            ),
      fontFamily: 'Roboto',
      useMaterial3: true,
      extensions: [palette],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      theme: _themeFor(_AppPalette.light, Brightness.light),
      darkTheme: _themeFor(_AppPalette.dark, Brightness.dark),
      themeMode: _lightMode ? ThemeMode.light : ThemeMode.dark,
      home: ProcessMonitorHome(
        isLightMode: _lightMode,
        onThemeChanged: (value) => setState(() => _lightMode = value),
      ),
    );
  }
}

class MonitoredProcess {
  MonitoredProcess({
    required this.name,
    required this.cpu,
    required this.memory,
    required this.icon,
    required this.color,
    required this.type,
    this.logoText,
    this.running = true,
  });

  final String name;
  final double cpu;
  final int memory;
  final IconData icon;
  final Color color;
  final String type;
  final String? logoText;
  bool running;
}

class ProcessMonitorHome extends StatefulWidget {
  const ProcessMonitorHome({
    required this.isLightMode,
    required this.onThemeChanged,
    super.key,
  });

  final bool isLightMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ProcessMonitorHome> createState() => _ProcessMonitorHomeState();
}

class _ProcessMonitorHomeState extends State<ProcessMonitorHome> {
  _AppPalette get _palette =>
      Theme.of(context).extension<_AppPalette>() ?? _AppPalette.dark;

  int _tab = 0;
  int _activityFilter = 0;
  int _processFilter = 0;
  bool _searching = false;
  String _query = '';
  bool _autoTermination = true;
  bool _notifications = true;
  double _cpuThreshold = 80;
  int _idleTimeMinutes = 15;
  int _updateIntervalSeconds = 5;
  final Set<String> _blacklistedApps = {'Instagram', 'TikTok', 'Facebook'};
  final List<_ActivityEntry> _recentActivity = [];
  MonitoredProcess? _selectedProcess;
  final _searchController = TextEditingController();

  final List<MonitoredProcess> _processes = [
    MonitoredProcess(
      name: 'Chrome',
      cpu: 28.5,
      memory: 420,
      icon: Icons.language_rounded,
      color: const Color(0xFF8894FF),
      type: 'Background',
    ),
    MonitoredProcess(
      name: 'YouTube',
      cpu: 18.2,
      memory: 310,
      icon: Icons.play_arrow_rounded,
      color: const Color(0xFFF2767B),
      type: 'Foreground',
    ),
    MonitoredProcess(
      name: 'Instagram',
      cpu: 12.1,
      memory: 249,
      icon: Icons.camera_alt_rounded,
      color: const Color(0xFF7556DE),
      type: 'Foreground',
    ),
    MonitoredProcess(
      name: 'Google Play Store',
      cpu: 8.7,
      memory: 180,
      icon: Icons.shopping_bag_rounded,
      color: const Color(0xFF5CC77D),
      type: 'System',
    ),
    MonitoredProcess(
      name: 'Settings',
      cpu: 5.3,
      memory: 120,
      icon: Icons.settings_rounded,
      color: const Color(0xFF6470DE),
      type: 'System',
    ),
    MonitoredProcess(
      name: 'WhatsApp',
      cpu: 3.8,
      memory: 205,
      icon: Icons.chat_rounded,
      color: const Color(0xFF25A65A),
      type: 'Foreground',
      logoText: 'W',
    ),
    MonitoredProcess(
      name: 'Spotify',
      cpu: 3.2,
      memory: 286,
      icon: Icons.music_note_rounded,
      color: const Color(0xFF1DB954),
      type: 'Foreground',
      logoText: 'S',
    ),
    MonitoredProcess(
      name: 'Gmail',
      cpu: 2.4,
      memory: 174,
      icon: Icons.mail_rounded,
      color: const Color(0xFFDB4437),
      type: 'Foreground',
      logoText: 'M',
    ),
    MonitoredProcess(
      name: 'Google Maps',
      cpu: 1.8,
      memory: 192,
      icon: Icons.location_on_rounded,
      color: const Color(0xFF4285F4),
      type: 'Foreground',
      logoText: 'M',
    ),
    MonitoredProcess(
      name: 'TikTok',
      cpu: 4.2,
      memory: 238,
      icon: Icons.music_note_rounded,
      color: const Color(0xFF202027),
      type: 'Foreground',
      logoText: 'T',
    ),
    MonitoredProcess(
      name: 'Facebook',
      cpu: 2.6,
      memory: 212,
      icon: Icons.facebook_rounded,
      color: const Color(0xFF1877F2),
      type: 'Foreground',
      logoText: 'f',
    ),
  ];

  static const _activityItems = [
    _ActivityEntry(
      title: 'Chrome started',
      subtitle: '2 min ago',
      icon: Icons.play_arrow_rounded,
      color: Color(0xFF5BCB79),
      category: 0,
    ),
    _ActivityEntry(
      title: 'CPU usage exceeded (45%)',
      subtitle: '5 min ago',
      icon: Icons.warning_rounded,
      color: Color(0xFFF27A7D),
      category: 2,
    ),
    _ActivityEntry(
      title: 'Chrome terminated automatically',
      subtitle: '5 min ago',
      icon: Icons.stop_rounded,
      color: Color(0xFFE43B46),
      category: 1,
    ),
    _ActivityEntry(
      title: 'YouTube running',
      subtitle: '12 min ago',
      icon: Icons.circle,
      color: Color(0xFF8790FF),
      category: 0,
    ),
    _ActivityEntry(
      title: 'System cleaned',
      subtitle: '15 min ago',
      icon: Icons.cleaning_services_rounded,
      color: Color(0xFF6047D0),
      category: 1,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDetail = _selectedProcess != null && _tab == 1;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (!isDetail) _buildHeader(),
            Expanded(
              child: isDetail
                  ? _buildProcessDetails(_selectedProcess!)
                  : IndexedStack(
                      index: _tab,
                      children: [
                        _buildDashboard(),
                        _buildProcesses(),
                        _buildActivity(),
                        _buildSettings(),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    const titles = [
      'Home',
      'Running Processes',
      'Process Activity',
      'Settings',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titles[_tab],
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
            ),
          ),
          if (_tab == 1)
            _circleButton(
              _searching ? Icons.close_rounded : Icons.search_rounded,
              onTap: () {
                setState(() {
                  _searching = !_searching;
                  _query = '';
                  _searchController.clear();
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    final cpuUsage = _activeProcesses
        .fold<double>(0, (total, process) => total + process.cpu)
        .clamp(0, 100)
        .floorToDouble();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
      children: [
        _card(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: _palette.accentSurface,
                    child: Icon(Icons.person_rounded, color: _palette.primary),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task Manager',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Your Device',
                          style: TextStyle(fontSize: 12, color: _palette.muted),
                        ),
                      ],
                    ),
                  ),
                  _circleButton(
                    Icons.notifications_rounded,
                    onTap: () =>
                        setState(() => _notifications = !_notifications),
                    badge: _notifications,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: CircularProgressIndicator(
                            value: cpuUsage / 100,
                            strokeWidth: 7,
                            backgroundColor: _palette.border,
                            valueColor: AlwaysStoppedAnimation(_palette.chart),
                          ),
                        ),
                        Text(
                          '${cpuUsage.round()}%',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _UsageValue(
                          label: 'CPU Usage',
                          value: '${cpuUsage.round()}%',
                          color: _palette.primary,
                        ),
                        SizedBox(height: 11),
                        _UsageValue(
                          label: 'RAM Usage',
                          value: '28%',
                          color: _palette.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              SizedBox(
                height: 132,
                width: double.infinity,
                child: _UsageSparkline(
                  processes: _activeProcesses,
                  totalCpu: cpuUsage,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          color: _palette.primary,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Top CPU Processes',
                      style: TextStyle(
                        color: _palette.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _selectTab(1),
                    child: Text(
                      'See All',
                      style: TextStyle(color: _palette.onPrimary, fontSize: 12),
                    ),
                  ),
                ],
              ),
              ..._activeProcesses
                  .take(3)
                  .map(
                    (process) => Padding(
                      padding: const EdgeInsets.only(top: 9),
                      child: _topProcessTile(process),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _topProcessTile(MonitoredProcess process) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _palette.accentSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _appIcon(process, size: 31),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        process.name,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Text(
                      '${process.cpu}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: process.cpu / 35,
                    minHeight: 4,
                    backgroundColor: _palette.border,
                    valueColor: AlwaysStoppedAnimation(_palette.primary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcesses() {
    final processes = _activeProcesses.where((process) {
      final matchesQuery = process.name.toLowerCase().contains(
        _query.toLowerCase(),
      );
      final matchesFilter =
          _processFilter == 0 ||
          (_processFilter == 1 && process.type != 'System') ||
          (_processFilter == 2 && process.type == 'System');
      return matchesQuery && matchesFilter;
    }).toList();

    return Column(
      children: [
        if (_searching)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search processes',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: _palette.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: _segmentedControl(
            labels: const ['All', 'Installed Apps', 'System'],
            selected: _processFilter,
            onChanged: (index) => setState(() => _processFilter = index),
          ),
        ),
        Expanded(
          child: processes.isEmpty
              ? Center(
                  child: Text(
                    'No processes found',
                    style: TextStyle(color: _palette.muted),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  children: [
                    ...processes.map(
                      (process) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _processTile(process),
                      ),
                    ),
                    const SizedBox(height: 2),
                    _card(
                      color: _palette.primary,
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          _roundIcon(
                            Icons.memory_rounded,
                            _palette.accentSurface,
                            size: 38,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Processes',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _palette.onPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${_activeProcesses.length + 37} Running',
                                style: TextStyle(
                                  color: _palette.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _processTile(MonitoredProcess process) {
    return InkWell(
      onTap: () => setState(() => _selectedProcess = process),
      borderRadius: BorderRadius.circular(16),
      child: _card(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _appIcon(process),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    process.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CPU: ${process.cpu}%  |  RAM: ${process.memory} MB',
                    style: TextStyle(color: _palette.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: _palette.muted),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessDetails(MonitoredProcess process) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 18),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _circleButton(
            Icons.arrow_back_rounded,
            onTap: () => setState(() => _selectedProcess = null),
          ),
        ),
        const SizedBox(height: 20),
        Column(
          children: [
            _appIcon(process, size: 54),
            const SizedBox(height: 10),
            Text(
              process.name,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              'com.android.${process.name.toLowerCase().replaceAll(' ', '')}',
              style: TextStyle(color: _palette.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF4DBB65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                process.running ? 'Running' : 'Stopped',
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                Icons.memory_rounded,
                'CPU Usage',
                '${process.cpu}%',
                '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                Icons.storage_rounded,
                'Memory',
                '${process.memory}',
                'MB',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                Icons.layers_rounded,
                'Type',
                process.type,
                '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(Icons.apps_rounded, 'State', 'Active', ''),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Process Management',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 46,
          child: FilledButton.icon(
            onPressed: process.running
                ? () => _confirmTermination(process)
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC81F26),
              disabledBackgroundColor: _palette.border,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(Icons.do_not_disturb_on_rounded, size: 18),
            label: Text(
              process.running ? 'Terminate Process' : 'Process Stopped',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 9),
        _card(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Auto Termination',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  _smallSwitch(
                    _autoTermination,
                    (value) => setState(() => _autoTermination = value),
                  ),
                ],
              ),
              Divider(height: 20, color: _palette.border),
              _settingValueRow(
                'Terminate if CPU >',
                '${_cpuThreshold.round()}%',
              ),
              const SizedBox(height: 10),
              _settingValueRow('Idle for (min)', '$_idleTimeMinutes'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _palette.accentSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 15,
                      color: _palette.primary,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Configure when monitored apps should be terminated.',
                        style: TextStyle(fontSize: 10, color: _palette.text),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricCard(IconData icon, String label, String value, String suffix) {
    return _card(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 17, color: _palette.primary),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 10, color: _palette.muted)),
          const SizedBox(height: 3),
          Text(
            '$value$suffix',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildActivity() {
    final items = [..._recentActivity, ..._activityItems]
        .where(
          (item) => _activityFilter == 0 || item.category == _activityFilter,
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 17),
          child: _segmentedControl(
            labels: const ['All', 'Terminations', 'Alerts'],
            selected: _activityFilter,
            onChanged: (index) => setState(() => _activityFilter = index),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(25, 0, 20, 20),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final itemColor = item.title == 'System cleaned'
                  ? _palette.primary
                  : item.color;
              return SizedBox(
                height: 68,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: itemColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(item.icon, size: 16, color: Colors.white),
                        ),
                        if (index != items.length - 1)
                          Expanded(
                            child: Container(width: 1, color: _palette.border),
                          ),
                      ],
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              style: TextStyle(
                                color: _palette.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSettings() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
      children: [
        _card(
          color: _palette.primary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _palette.accentSurface,
                child: Icon(Icons.person_rounded, color: _palette.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bhavesh Dave',
                      style: TextStyle(
                        color: _palette.onPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Device Monitor',
                      style: TextStyle(
                        fontSize: 10,
                        color: _palette.onPrimary.withValues(alpha: .75),
                      ),
                    ),
                  ],
                ),
              ),
              _roundIcon(Icons.edit_rounded, _palette.accentSurface, size: 30),
            ],
          ),
        ),
        const SizedBox(height: 17),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Auto Termination',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            _smallSwitch(
              _autoTermination,
              (value) => setState(() => _autoTermination = value),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _card(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _settingsRow(
                Icons.speed_rounded,
                'CPU Threshold',
                '${_cpuThreshold.round()}%',
                onTap: _editCpuThreshold,
              ),
              _settingsDivider(),
              _settingsRow(
                Icons.timer_outlined,
                'Idle Time',
                '$_idleTimeMinutes min',
                onTap: _editIdleTime,
              ),
              _settingsDivider(),
              _settingsRow(
                Icons.block_rounded,
                'Blacklist Apps',
                '${_blacklistedApps.length} apps',
                onTap: _editBlacklist,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Monitoring',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 9),
        _card(
          padding: EdgeInsets.zero,
          child: _settingsRow(
            Icons.update_rounded,
            'Update Interval',
            '$_updateIntervalSeconds sec',
            onTap: _editUpdateInterval,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Theme',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 9),
        _card(
          padding: const EdgeInsets.all(8),
          child: _segmentedControl(
            labels: const ['Dark Mode', 'Light Mode'],
            selected: widget.isLightMode ? 1 : 0,
            onChanged: (index) => widget.onThemeChanged(index == 1),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 9),
        _card(
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              _roundIcon(
                Icons.notifications_active_outlined,
                _palette.accentSurface,
                size: 32,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Alerts & notifications',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              _smallSwitch(
                _notifications,
                (value) => setState(() => _notifications = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'About',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 9),
        _card(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'App Version',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ),
              Text(
                'v1.0.0',
                style: TextStyle(color: _palette.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    final isDetail = _selectedProcess != null && _tab == 1;
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 76,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 55,
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 3),
            decoration: BoxDecoration(
              color: _palette.accentSurface,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                _navItem(0, Icons.home_rounded, 'Home', isDetail),
                _navItem(1, Icons.memory_rounded, 'Processes', isDetail),
                _navItem(2, Icons.show_chart_rounded, 'Activity', isDetail),
                _navItem(3, Icons.settings_rounded, 'Settings', isDetail),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, bool isDetail) {
    final selectedIndex = index;
    final selected = isDetail ? index == 1 : _tab == selectedIndex;
    return Expanded(
      child: InkWell(
        onTap: () => _selectTab(selectedIndex),
        borderRadius: BorderRadius.circular(25),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? _palette.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected ? _palette.onPrimary : _palette.muted,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    color: selected ? _palette.onPrimary : _palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() {
      _tab = index;
      _selectedProcess = null;
      if (index != 1) {
        _searching = false;
        _query = '';
        _searchController.clear();
      }
    });
  }

  Future<void> _confirmTermination(MonitoredProcess process) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terminate process?'),
        content: Text(
          'Stop ${process.name}? This demo only updates the app display.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC81F26),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Terminate'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        process.running = false;
        _recentActivity.insert(
          0,
          _ActivityEntry(
            title: '${process.name} force terminated',
            subtitle: 'Just now',
            icon: Icons.stop_rounded,
            color: const Color(0xFFE43B46),
            category: 1,
          ),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${process.name} marked as stopped')),
      );
    }
  }

  Future<void> _editCpuThreshold() => _editSliderSetting(
    title: 'CPU Threshold',
    initialValue: _cpuThreshold,
    minimum: 10,
    maximum: 100,
    divisions: 90,
    formatValue: (value) => '${value.round()}%',
    onSave: (value) => _cpuThreshold = value,
  );

  Future<void> _editIdleTime() => _editSliderSetting(
    title: 'Idle Time',
    initialValue: _idleTimeMinutes.toDouble(),
    minimum: 1,
    maximum: 120,
    divisions: 119,
    formatValue: (value) => '${value.round()} min',
    onSave: (value) => _idleTimeMinutes = value.round(),
  );

  Future<void> _editUpdateInterval() => _editSliderSetting(
    title: 'Update Interval',
    initialValue: _updateIntervalSeconds.toDouble(),
    minimum: 1,
    maximum: 60,
    divisions: 59,
    formatValue: (value) => '${value.round()} sec',
    onSave: (value) => _updateIntervalSeconds = value.round(),
  );

  Future<void> _editSliderSetting({
    required String title,
    required double initialValue,
    required double minimum,
    required double maximum,
    required int divisions,
    required String Function(double) formatValue,
    required ValueChanged<double> onSave,
  }) async {
    var value = initialValue;
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatValue(value),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Slider(
                value: value,
                min: minimum,
                max: maximum,
                divisions: divisions,
                label: formatValue(value),
                onChanged: (newValue) => setDialogState(() => value = newValue),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, value),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() => onSave(result));
    }
  }

  Future<void> _editBlacklist() async {
    final availableApps = _processes
        .where((process) => process.type != 'System')
        .toList();
    final selectedApps = Set<String>.of(_blacklistedApps);
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Blacklist Apps'),
          content: SizedBox(
            width: 360,
            height: 320,
            child: ListView(
              children: availableApps.map((process) {
                final selected = selectedApps.contains(process.name);
                return CheckboxListTile(
                  value: selected,
                  title: Text(process.name),
                  subtitle: Text(process.type),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (value) {
                    setDialogState(() {
                      if (value == true) {
                        selectedApps.add(process.name);
                      } else {
                        selectedApps.remove(process.name);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (shouldSave == true && mounted) {
      setState(() {
        _blacklistedApps
          ..clear()
          ..addAll(selectedApps);
      });
    }
  }

  Widget _circleButton(
    IconData icon, {
    required VoidCallback onTap,
    bool badge = false,
  }) {
    return Material(
      color: _palette.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 18, color: _palette.text),
              if (badge)
                const Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(0xFFFF6572),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segmentedControl({
    required List<String> labels,
    required int selected,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _palette.surface,
        border: Border.all(color: _palette.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final isSelected = selected == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? _palette.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected ? _palette.onPrimary : _palette.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry? padding,
    Color? color,
  }) {
    final cardColor = color ?? _palette.surface;
    return Container(
      padding: padding ?? const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: color == null ? _palette.border : Colors.transparent,
        ),
      ),
      child: child,
    );
  }

  Widget _roundIcon(IconData icon, Color color, {double size = 34}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(
        icon,
        size: size * .5,
        color: widget.isLightMode && color == _palette.accentSurface
            ? _palette.primary
            : Colors.white,
      ),
    );
  }

  Widget _appIcon(MonitoredProcess process, {double size = 38}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: process.color,
        borderRadius: BorderRadius.circular(size * .32),
      ),
      alignment: Alignment.center,
      child: process.logoText == null
          ? Icon(process.icon, color: Colors.white, size: size * .56)
          : Text(
              process.logoText!,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * .58,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
    );
  }

  Widget _smallSwitch(bool value, ValueChanged<bool> onChanged) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: _palette.primary,
      activeThumbColor: _palette.onPrimary,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _settingValueRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: _palette.muted),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _settingsRow(
    IconData icon,
    String title,
    String value, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        child: Row(
          children: [
            _roundIcon(icon, _palette.accentSurface, size: 30),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(value, style: TextStyle(fontSize: 10, color: _palette.muted)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 17, color: _palette.muted),
          ],
        ),
      ),
    );
  }

  Widget _settingsDivider() =>
      Divider(height: 1, indent: 50, endIndent: 10, color: _palette.border);

  List<MonitoredProcess> get _activeProcesses =>
      _processes.where((process) => process.running).toList();
}

class _UsageValue extends StatelessWidget {
  const _UsageValue({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette =
        Theme.of(context).extension<_AppPalette>() ?? _AppPalette.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: palette.muted)),
        const SizedBox(height: 3),
        Row(
          children: [
            Icon(Icons.circle, size: 8, color: color),
            const SizedBox(width: 5),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(width: 5),
            Icon(Icons.trending_up_rounded, color: color, size: 13),
          ],
        ),
      ],
    );
  }
}

class _UsageSparkline extends StatefulWidget {
  const _UsageSparkline({required this.processes, required this.totalCpu});

  final List<MonitoredProcess> processes;
  final double totalCpu;

  @override
  State<_UsageSparkline> createState() => _UsageSparklineState();
}

class _UsageSparklineState extends State<_UsageSparkline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  int? _selectedIndex;

  _AppPalette get _palette =>
      Theme.of(context).extension<_AppPalette>() ?? _AppPalette.dark;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant _UsageSparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_signature(oldWidget) != _signature(widget)) {
      _selectedIndex = null;
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _signature(_UsageSparkline chart) =>
      '${chart.totalCpu}|${chart.processes.map((p) => '${p.name}:${p.cpu}:${p.memory}').join('|')}';

  List<_CpuSample> get _samples {
    const trend = [0.0, 0.28, 0.22, 0.46, 0.38, 0.63, 0.54, 0.81, 1.0];
    final highestCpuProcess = widget.processes.isEmpty
        ? null
        : widget.processes.reduce((a, b) => a.cpu >= b.cpu ? a : b);
    return List.generate(trend.length, (index) {
      MonitoredProcess? process;
      if (index > 0 && widget.processes.isNotEmpty) {
        process = index == trend.length - 1
            ? highestCpuProcess
            : widget.processes[(index - 1) % widget.processes.length];
      }
      return _CpuSample(
        totalCpu: widget.totalCpu * trend[index],
        process: process,
      );
    });
  }

  void _selectAt(Offset position, Size size) {
    const plotLeft = 28.0;
    const plotRight = 8.0;
    final plotWidth = size.width - plotLeft - plotRight;
    if (plotWidth <= 0) return;
    final fraction = ((position.dx - plotLeft) / plotWidth).clamp(0.0, 1.0);
    final index = (fraction * (_samples.length - 1)).round();
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
  }

  void _clearSelection(PointerExitEvent event) {
    if (event.kind == PointerDeviceKind.mouse && _selectedIndex != null) {
      setState(() => _selectedIndex = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final samples = _samples;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 132);
        return MouseRegion(
          onHover: (event) => _selectAt(event.localPosition, size),
          onExit: _clearSelection,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (event) => _selectAt(event.localPosition, size),
            onHorizontalDragUpdate: (event) =>
                _selectAt(event.localPosition, size),
            child: SizedBox(
              height: size.height,
              width: size.width,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) => CustomPaint(
                        painter: _SparklinePainter(
                          samples: samples,
                          palette: _palette,
                          progress: Curves.easeOutCubic.transform(
                            _animationController.value,
                          ),
                          selectedIndex: _selectedIndex,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 39,
                    child: _buildTooltip(samples),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTooltip(List<_CpuSample> samples) {
    final selected = _selectedIndex == null
        ? null
        : samples[_selectedIndex!.clamp(0, samples.length - 1).toInt()];
    final process = selected?.process;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: selected == null ? Colors.transparent : _palette.accentSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: selected == null
          ? Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Hover or drag over the graph to inspect usage',
                style: TextStyle(color: _palette.muted, fontSize: 10),
              ),
            )
          : Row(
              children: [
                if (process != null) ...[
                  _processIcon(process, size: 25),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        process?.name ?? 'Usage baseline',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (process != null)
                        Text(
                          'App CPU ${process.cpu}%  ·  RAM ${process.memory} MB',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _palette.muted, fontSize: 9),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Total ${selected.totalCpu.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: _palette.chart,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _processIcon(MonitoredProcess process, {required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: process.color,
        borderRadius: BorderRadius.circular(size * .32),
      ),
      alignment: Alignment.center,
      child: process.logoText == null
          ? Icon(process.icon, color: Colors.white, size: size * .56)
          : Text(
              process.logoText!,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * .58,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
    );
  }
}

class _CpuSample {
  const _CpuSample({required this.totalCpu, required this.process});

  final double totalCpu;
  final MonitoredProcess? process;
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.samples,
    required this.palette,
    required this.progress,
    required this.selectedIndex,
  });

  final List<_CpuSample> samples;
  final _AppPalette palette;
  final double progress;
  final int? selectedIndex;

  static const _plotLeft = 28.0;
  static const _plotRight = 8.0;
  static const _plotTop = 46.0;
  static const _plotBottomPadding = 12.0;

  Offset _pointFor(int index, Size size) {
    final plotWidth = size.width - _plotLeft - _plotRight;
    final plotHeight = size.height - _plotTop - _plotBottomPadding;
    final baseline = size.height - _plotBottomPadding;
    final sample = samples[index];
    final x = _plotLeft + plotWidth * index / (samples.length - 1);
    final usage = sample.totalCpu.clamp(0, 100).toDouble();
    final y = baseline - plotHeight * usage / 100;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final baseline = size.height - _plotBottomPadding;
    final plotHeight = baseline - _plotTop;
    final plotWidth = size.width - _plotLeft - _plotRight;
    final gridPaint = Paint()
      ..color = palette.grid.withValues(alpha: .75)
      ..strokeWidth = 1;

    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = baseline - plotHeight * fraction;
      canvas.drawLine(
        Offset(_plotLeft, y),
        Offset(size.width - _plotRight, y),
        gridPaint,
      );
      _drawLabel(canvas, '${(fraction * 100).round()}%', Offset(0, y - 5));
    }

    if (samples.length < 2) return;
    final points = List.generate(
      samples.length,
      (index) => _pointFor(index, size),
    );
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      line.lineTo(points[i].dx, points[i].dy);
    }
    final fill = Path.from(line)
      ..lineTo(points.last.dx, baseline)
      ..lineTo(points.first.dx, baseline)
      ..close();
    final revealProgress = progress.clamp(0.0, 1.0).toDouble();
    final revealRight = _plotLeft + plotWidth * revealProgress;
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(_plotLeft - 1, _plotTop - 1, revealRight, baseline + 1),
    );
    if (revealProgress > 0) {
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              palette.chartFill.withValues(alpha: .34),
              Colors.transparent,
            ],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = palette.chart
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      if (point.dx > revealRight) break;
      canvas.drawCircle(
        point,
        i == selectedIndex ? 5 : 2,
        Paint()..color = i == selectedIndex ? palette.surface : palette.chart,
      );
    }

    if (selectedIndex != null) {
      final selectedPoint =
          points[selectedIndex!.clamp(0, points.length - 1).toInt()];
      if (selectedPoint.dx <= revealRight) {
        canvas.drawLine(
          Offset(selectedPoint.dx, _plotTop),
          Offset(selectedPoint.dx, baseline),
          Paint()
            ..color = Colors.white.withValues(alpha: .24)
            ..strokeWidth = 1,
        );
        canvas.drawCircle(selectedPoint, 4, Paint()..color = palette.surface);
        canvas.drawCircle(
          selectedPoint,
          7,
          Paint()
            ..color = palette.chart.withValues(alpha: .35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
    canvas.restore();
  }

  void _drawLabel(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: palette.muted, fontSize: 8),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.samples != samples ||
      oldDelegate.palette != palette;
}

class _ActivityEntry {
  const _ActivityEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.category,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int category;
}
