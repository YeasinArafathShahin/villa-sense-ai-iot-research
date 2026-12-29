import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const SmartVillaApp());

// ---------------------------------------------------------------------------
// Design Tokens
// ---------------------------------------------------------------------------
abstract final class VillaPalette {
  static const bg = Color(0xFF050A14);
  static const surface = Color(0xFF0C1526);
  static const card = Color(0xFF111D33);
  static const border = Color(0xFF1E2E4A);
  static const primary = Color(0xFF14B8A6);
  static const sky = Color(0xFF38BDF8);
  static const amber = Color(0xFFF59E0B);
  static const emerald = Color(0xFF10B981);
  static const rose = Color(0xFFF43F5E);
  static const muted = Color(0xFF94A3B8);
}

class SmartVillaApp extends StatelessWidget {
  const SmartVillaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: VillaPalette.primary,
      brightness: Brightness.dark,
      surface: VillaPalette.surface,
    );

    return MaterialApp(
      title: 'Smart Villa OS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: VillaPalette.bg,
        dividerColor: VillaPalette.border,
        appBarTheme: const AppBarTheme(
          backgroundColor: VillaPalette.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: VillaPalette.card,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: VillaPalette.border, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: VillaPalette.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: VillaPalette.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: VillaPalette.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: VillaPalette.primary, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: VillaPalette.surface,
          indicatorColor: VillaPalette.primary.withValues(alpha: 0.18),
          elevation: 0,
          height: 68,
        ),
        navigationRailTheme: NavigationRailThemeData(
          backgroundColor: VillaPalette.surface,
          indicatorColor: VillaPalette.primary.withValues(alpha: 0.18),
          selectedIconTheme: const IconThemeData(color: VillaPalette.primary),
          selectedLabelTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelTextStyle: const TextStyle(
            color: VillaPalette.muted,
            fontSize: 12,
          ),
        ),
      ),
      home: const SmartVillaShell(),
    );
  }
}

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------
class VillaDevice {
  final String id;
  final String name;
  final String room;
  final String category; // Power, Water, House, Camera
  final String type; // AC, Camera, Light, Speaker, Sensor, Plug, Valve
  final String brand;
  final String protocol;
  final double powerWatts;
  bool isOn;

  VillaDevice({
    required this.id,
    required this.name,
    required this.room,
    required this.category,
    required this.type,
    required this.brand,
    required this.protocol,
    this.isOn = true,
    this.powerWatts = 0,
  });
}

class SecurityEvent {
  final String title;
  final String detail;
  final String time;
  final Color color;

  const SecurityEvent({
    required this.title,
    required this.detail,
    required this.time,
    required this.color,
  });
}

class ChatMessage {
  final bool isUser;
  final String text;
  final String time;
  final String? actionBadge;

  const ChatMessage({
    required this.isUser,
    required this.text,
    required this.time,
    this.actionBadge,
  });
}

class KnownFace {
  final String name;
  final String role;
  final int samples;

  const KnownFace({
    required this.name,
    required this.role,
    required this.samples,
  });
}

// ---------------------------------------------------------------------------
// State Controller (decouples sensor ticks from widget layout tree)
// ---------------------------------------------------------------------------
class VillaController extends ChangeNotifier {
  static const List<String> rooms = [
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Gym',
    'Garage',
    'Garden',
  ];

  static const List<String> categories = [
    'All',
    'Power',
    'Water',
    'House',
    'Camera',
  ];

  final Random _rng = Random();
  Timer? _timer;

  final Map<String, double> roomTemp = {
    'Living Room': 24.5,
    'Bedroom': 22.8,
    'Kitchen': 26.1,
    'Gym': 23.9,
    'Garage': 27.0,
    'Garden': 28.4,
  };

  double targetTemp = 22.0;
  int humidity = 47;
  int co2 = 640;
  int outdoorAqi = 40;
  int waterTankPct = 76;
  int soilMoisturePct = 52;
  bool windowOpen = false;
  bool gateLocked = true;
  bool garageOpen = false;
  bool unknownAtGate = false;

  late final List<VillaDevice> devices;
  final List<KnownFace> knownFaces = [
    const KnownFace(name: 'Owner', role: 'Admin', samples: 18),
    const KnownFace(name: 'Family Member', role: 'Resident', samples: 12),
  ];
  final List<SecurityEvent> events = [];
  final List<ChatMessage> messages = [];

  VillaController() {
    devices = [
      VillaDevice(id: 'd1', name: 'Living Room AC', room: 'Living Room', category: 'House', type: 'AC', brand: 'Daikin', protocol: 'IR Blaster', powerWatts: 1250),
      VillaDevice(id: 'd2', name: 'Living Lights', room: 'Living Room', category: 'Power', type: 'Light', brand: 'Zigbee', protocol: 'Matter', powerWatts: 65),
      VillaDevice(id: 'd3', name: 'Bedroom AC', room: 'Bedroom', category: 'House', type: 'AC', brand: 'LG', protocol: 'IR Blaster', isOn: false, powerWatts: 980),
      VillaDevice(id: 'd4', name: 'Kitchen Main Plug', room: 'Kitchen', category: 'Power', type: 'Plug', brand: 'Generic', protocol: 'MQTT', powerWatts: 420),
      VillaDevice(id: 'd5', name: 'Kitchen Cam', room: 'Kitchen', category: 'Camera', type: 'Camera', brand: 'Reolink', protocol: 'RTSP / ONVIF', powerWatts: 8),
      VillaDevice(id: 'd6', name: 'Gym AC', room: 'Gym', category: 'House', type: 'AC', brand: 'Samsung', protocol: 'IR Blaster', isOn: false, powerWatts: 1100),
      VillaDevice(id: 'd7', name: 'Gym Speaker', room: 'Gym', category: 'House', type: 'Speaker', brand: 'IP Audio', protocol: 'HTTP / MQTT', powerWatts: 25),
      VillaDevice(id: 'd8', name: 'Gym Cam', room: 'Gym', category: 'Camera', type: 'Camera', brand: 'Tapo', protocol: 'RTSP', powerWatts: 7),
      VillaDevice(id: 'd9', name: 'Garage Cam', room: 'Garage', category: 'Camera', type: 'Camera', brand: 'Hikvision', protocol: 'RTSP / ONVIF', powerWatts: 10),
      VillaDevice(id: 'd10', name: 'Garden Valve', room: 'Garden', category: 'Water', type: 'Valve', brand: 'ESP32 Relay', protocol: 'MQTT', isOn: false, powerWatts: 300),
      VillaDevice(id: 'd11', name: 'Front Gate Cam', room: 'Garden', category: 'Camera', type: 'Camera', brand: 'Hikvision', protocol: 'RTSP / ONVIF', powerWatts: 10),
    ];

    addEvent('System Ready', '6 zones active in live simulator mode.', VillaPalette.primary);
    messages.add(
      ChatMessage(
        isUser: false,
        text:
            'Welcome back. Ask anything about power, water, air quality, or security, or run commands like "cool the bedroom to 21", "open garage", "turn off everything in kitchen", "I am going home", or "good night".',
        time: _now(),
      ),
    );
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _now() {
    final n = DateTime.now();
    return '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
  }

  double get totalPowerKw =>
      devices.where((d) => d.isOn).fold<double>(120, (s, d) => s + d.powerWatts) /
      1000.0;

  int get activeDeviceCount => devices.where((d) => d.isOn).length;

  List<VillaDevice> get cameras =>
      devices.where((d) => d.type == 'Camera').toList();

  bool get irrigationOn =>
      devices.any((d) => d.type == 'Valve' && d.room == 'Garden' && d.isOn);

  String get airLabel => co2 < 700
      ? 'Fresh'
      : co2 < 1000
          ? 'Moderate'
          : 'Poor';

  Color get airColor => co2 < 700
      ? VillaPalette.emerald
      : co2 < 1000
          ? VillaPalette.amber
          : VillaPalette.rose;

  void addEvent(String title, String detail, Color color) {
    events.insert(0, SecurityEvent(title: title, detail: detail, time: _now(), color: color));
    if (events.length > 25) events.removeLast();
  }

  void _tick() {
    for (final room in rooms) {
      final acOn = devices.any((d) => d.room == room && d.type == 'AC' && d.isOn);
      final cur = roomTemp[room] ?? 24.0;
      if (acOn && cur > targetTemp) {
        roomTemp[room] = (cur - 0.15).clamp(16.0, 40.0);
      } else if (!acOn) {
        roomTemp[room] = (cur + (_rng.nextDouble() * 0.10 - 0.03)).clamp(16.0, 40.0);
      }
    }
    co2 = windowOpen
        ? max(410, co2 - 22)
        : min(1800, co2 + _rng.nextInt(14));
    humidity = (humidity + _rng.nextInt(3) - 1).clamp(25, 85);
    if (irrigationOn) {
      soilMoisturePct = min(94, soilMoisturePct + 2);
      waterTankPct = max(10, waterTankPct - 1);
    } else {
      soilMoisturePct = max(20, soilMoisturePct - (_rng.nextInt(6) == 0 ? 1 : 0));
    }
    notifyListeners();
  }

  void toggleDevice(VillaDevice d, bool value) {
    d.isOn = value;
    notifyListeners();
  }

  void toggleGate() {
    gateLocked = !gateLocked;
    if (!gateLocked) unknownAtGate = false;
    addEvent(
      gateLocked ? 'Gate Locked' : 'Gate Unlocked',
      'Updated manually from dashboard.',
      gateLocked ? VillaPalette.emerald : VillaPalette.amber,
    );
    notifyListeners();
  }

  void toggleGarage() {
    garageOpen = !garageOpen;
    addEvent(
      garageOpen ? 'Garage Opened' : 'Garage Closed',
      'Updated manually from dashboard.',
      garageOpen ? VillaPalette.amber : VillaPalette.emerald,
    );
    notifyListeners();
  }

  void toggleWindow(bool value) {
    windowOpen = value;
    addEvent(
      value ? 'Window Opened' : 'Window Closed',
      'Motorized actuator triggered.',
      VillaPalette.primary,
    );
    notifyListeners();
  }

  void setTargetTemp(double value) {
    targetTemp = value;
    notifyListeners();
  }

  void addDevice(VillaDevice d) {
    devices.add(d);
    addEvent('Device Added', '${d.name} connected to ${d.room}.', VillaPalette.primary);
    notifyListeners();
  }

  void removeDevice(String id) {
    devices.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  void triggerUnknownVisitor() {
    unknownAtGate = true;
    gateLocked = true;
    addEvent('Unknown Visitor', 'Front gate auto-blocked.', VillaPalette.rose);
    notifyListeners();
  }

  void resolveVisitor({required String mode}) {
    unknownAtGate = false;
    if (mode == 'allow') {
      gateLocked = false;
      addEvent('Guest Allowed', 'Gate unlocked remotely.', VillaPalette.emerald);
    } else if (mode == 'save') {
      gateLocked = true;
      knownFaces.add(KnownFace(name: 'Visitor #${knownFaces.length + 1}', role: 'Guest', samples: 3));
      addEvent('Face Enrolled', 'Added sample for ML recognition.', VillaPalette.primary);
    } else {
      gateLocked = true;
      addEvent('Visitor Blocked', 'Gate kept locked.', VillaPalette.amber);
    }
    notifyListeners();
  }

  String? _detectRoom(String q) {
    for (final r in rooms) {
      final low = r.toLowerCase();
      if (q.contains(low) || (low == 'living room' && q.contains('living'))) {
        return r;
      }
    }
    return null;
  }

  String? _detectType(String q) {
    if (q.contains('light') || q.contains('lamp')) return 'Light';
    if (q.contains('ac') || q.contains('cool') || q.contains('air cond')) return 'AC';
    if (q.contains('cam') || q.contains('cctv')) return 'Camera';
    if (q.contains('speaker') || q.contains('music') || q.contains('audio')) return 'Speaker';
    if (q.contains('plug') || q.contains('socket')) return 'Plug';
    if (q.contains('valve') || q.contains('irrigat') || q.contains('water')) return 'Valve';
    return null;
  }

  VillaDevice? sendAiMessage(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) return null;
    messages.add(ChatMessage(isUser: true, text: clean, time: _now()));

    final q = clean.toLowerCase();
    final turnOn = q.contains('turn on') || q.contains('switch on') || q.contains('start') || q.contains('enable') || q.contains('cool') || q.contains('open');
    final turnOff = q.contains('turn off') || q.contains('switch off') || q.contains('stop') || q.contains('disable') || q.contains('shut off') || q.contains('close');
    final tempMatch = RegExp(r'\b(1[6-9]|2[0-9]|30)\b').firstMatch(q);
    final extractedTemp = tempMatch != null ? double.parse(tempMatch.group(1)!) : null;
    final room = _detectRoom(q);
    final type = _detectType(q);

    VillaDevice? cameraToOpen;
    String reply;
    String? badge;

    if (q.contains('going home') || q.contains('coming home') || q.contains('arrive')) {
      final actions = <String>[];
      if (outdoorAqi <= 75 && co2 >= 550) {
        windowOpen = true;
        actions.add('opened window (AQI $outdoorAqi)');
      } else if (outdoorAqi > 75) {
        windowOpen = false;
        actions.add('kept window closed (poor AQI $outdoorAqi)');
      }
      if (extractedTemp != null) targetTemp = extractedTemp;
      for (final d in devices.where((d) => d.room == 'Living Room' && (d.type == 'AC' || d.type == 'Light'))) {
        d.isOn = true;
      }
      actions.add('set Living Room AC to ${targetTemp.round()}°C and turned lights on');
      reply = 'Preparing your villa: ${actions.join(', ')}.';
      badge = 'Scene: Going Home';
      addEvent('AI Pre-Arrival', reply, VillaPalette.primary);
    } else if (q.contains('good night') || q.contains('sleep') || q.contains('bedtime')) {
      gateLocked = true;
      garageOpen = false;
      windowOpen = false;
      for (final d in devices) {
        if (d.room == 'Bedroom' && d.type == 'AC') {
          d.isOn = true;
        } else if (d.type == 'Light' || d.type == 'Plug' || d.type == 'Valve') {
          d.isOn = false;
        }
      }
      reply = 'Good night routine complete: gate locked, garage closed, window shut, lights/plugs off, bedroom AC active.';
      badge = 'Scene: Good Night';
      addEvent('AI Good Night', reply, VillaPalette.sky);
    } else if (q.contains('garage') && !q.contains('cam')) {
      garageOpen = q.contains('open');
      reply = garageOpen ? 'Garage door opened.' : 'Garage door closed and secured.';
      badge = garageOpen ? 'Garage Opened' : 'Garage Closed';
      addEvent('AI Garage', reply, garageOpen ? VillaPalette.amber : VillaPalette.emerald);
    } else if ((q.contains('gate') || q.contains('front door')) && !q.contains('cam')) {
      gateLocked = !(q.contains('unlock') || q.contains('open'));
      if (!gateLocked) unknownAtGate = false;
      reply = gateLocked ? 'Front gate locked.' : 'Front gate unlocked.';
      badge = gateLocked ? 'Gate Locked' : 'Gate Unlocked';
      addEvent('AI Gate', reply, gateLocked ? VillaPalette.emerald : VillaPalette.amber);
    } else if (q.contains('window')) {
      if (q.contains('open') && outdoorAqi > 100) {
        reply = 'Outdoor AQI is $outdoorAqi (poor). Kept window closed to protect indoor air.';
      } else {
        windowOpen = q.contains('open');
        reply = windowOpen ? 'Motorized window opened (AQI $outdoorAqi).' : 'Motorized window closed.';
        badge = windowOpen ? 'Window Opened' : 'Window Closed';
      }
    } else if ((q.contains('show') || q.contains('view') || q.contains('open') || q.contains('watch')) && type == 'Camera') {
      final list = devices.where((d) => d.type == 'Camera' && (room == null || d.room == room)).toList();
      if (list.isNotEmpty) {
        cameraToOpen = list.first;
        reply = 'Opening ${cameraToOpen.name} (${cameraToOpen.room}).';
        badge = 'Camera Opened';
      } else {
        reply = 'No camera found in ${room ?? "that room"}. Add one from Devices.';
      }
    } else if (room != null && q.contains('everything') && (turnOff || turnOn)) {
      final state = turnOn && !turnOff;
      final list = devices.where((d) => d.room == room && d.type != 'Camera').toList();
      for (final d in list) {
        d.isOn = state;
      }
      reply = 'Turned ${state ? "ON" : "OFF"} ${list.length} devices in $room (cameras kept online).';
      badge = '$room: All ${state ? "ON" : "OFF"}';
    } else if ((turnOn || turnOff || extractedTemp != null) && (room != null || type != null)) {
      final list = devices.where((d) => (room == null || d.room == room) && (type == null || d.type == type)).toList();
      if (list.isEmpty) {
        reply = 'No matching ${type ?? "device"} found in ${room ?? "the villa"}.';
      } else {
        if (extractedTemp != null) targetTemp = extractedTemp;
        final state = !(turnOff && !turnOn);
        for (final d in list) {
          d.isOn = state;
        }
        final names = list.map((e) => e.name).join(', ');
        reply = '${state ? "Turned on" : "Turned off"} $names${extractedTemp != null && list.any((d) => d.type == "AC") ? " targeting ${targetTemp.round()}°C" : ""}.';
        badge = '${list.length} device(s) updated';
      }
    } else if (q.contains('power') || q.contains('electric') || q.contains('energy') || q.contains('watt')) {
      final active = devices.where((d) => d.isOn).toList()..sort((a, b) => b.powerWatts.compareTo(a.powerWatts));
      final top = active.isNotEmpty ? '${active.first.name} (${active.first.powerWatts.round()}W)' : 'none';
      reply = 'Live load is ${totalPowerKw.toStringAsFixed(2)} kW across ${active.length} active devices. Highest draw: $top.';
    } else if (q.contains('water') || q.contains('tank') || q.contains('soil') || q.contains('garden')) {
      reply = 'Water tank is $waterTankPct%, soil moisture is $soilMoisturePct%, irrigation is ${irrigationOn ? "ON" : "OFF"}.';
    } else if (q.contains('air') || q.contains('co2') || q.contains('oxygen') || q.contains('aqi')) {
      reply = 'CO2 is $co2 ppm ($airLabel), humidity $humidity%, outdoor AQI $outdoorAqi.';
    } else if (q.contains('temp') || q.contains('hot') || q.contains('cold')) {
      reply = room != null
          ? '$room is ${roomTemp[room]?.toStringAsFixed(1)}°C (AC target ${targetTemp.round()}°C).'
          : roomTemp.entries.map((e) => '${e.key}: ${e.value.toStringAsFixed(1)}°C').join(' • ');
    } else if (q.contains('status') || q.contains('summary') || q.contains('how is')) {
      reply = 'Summary: ${totalPowerKw.toStringAsFixed(2)} kW, tank $waterTankPct%, CO2 $co2 ppm ($airLabel), gate ${gateLocked ? "locked" : "unlocked"}, garage ${garageOpen ? "open" : "closed"}, $activeDeviceCount/${devices.length} devices ON.';
    } else {
      reply = 'Try: "cool bedroom to 21", "turn off everything in kitchen", "show garage camera", "how much power am I using?", or "good night".';
    }

    messages.add(ChatMessage(isUser: false, text: reply, time: _now(), actionBadge: badge));
    notifyListeners();
    return cameraToOpen;
  }
}

// ---------------------------------------------------------------------------
// App Shell & Screens
// ---------------------------------------------------------------------------
class SmartVillaShell extends StatefulWidget {
  const SmartVillaShell({super.key});

  @override
  State<SmartVillaShell> createState() => _SmartVillaShellState();
}

class _SmartVillaShellState extends State<SmartVillaShell> {
  final VillaController _ctrl = VillaController();
  final TextEditingController _chatCtrl = TextEditingController();
  final ScrollController _chatScroll = ScrollController();

  int _tab = 0;
  String _selectedRoom = 'All';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _ctrl.dispose();
    _chatCtrl.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  IconData _roomIcon(String room) {
    switch (room) {
      case 'Living Room':
        return Icons.weekend_outlined;
      case 'Bedroom':
        return Icons.bed_outlined;
      case 'Kitchen':
        return Icons.kitchen_outlined;
      case 'Gym':
        return Icons.fitness_center;
      case 'Garage':
        return Icons.garage_outlined;
      case 'Garden':
        return Icons.yard_outlined;
      default:
        return Icons.room_outlined;
    }
  }

  IconData _deviceIcon(String type) {
    switch (type) {
      case 'Camera':
        return Icons.videocam;
      case 'AC':
        return Icons.ac_unit;
      case 'Light':
        return Icons.lightbulb_outline;
      case 'Speaker':
        return Icons.speaker;
      case 'Plug':
        return Icons.power_outlined;
      case 'Valve':
        return Icons.water_drop_outlined;
      default:
        return Icons.sensors;
    }
  }

  void _sendChat(String text) {
    final cam = _ctrl.sendAiMessage(text);
    _chatCtrl.clear();
    if (cam != null) {
      Future.microtask(() => _openCameraViewer(cam));
    }
    Future.delayed(const Duration(milliseconds: 90), () {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(
          _chatScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openCameraViewer(VillaDevice cam) {
    bool micOn = false;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Dialog(
          backgroundColor: VillaPalette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: VillaPalette.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
                  child: Row(
                    children: [
                      const Icon(Icons.videocam, color: VillaPalette.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${cam.name} • ${cam.room}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const _StatusPill(label: 'RTSP', color: VillaPalette.emerald),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    color: Colors.black,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _ctrl.unknownAtGate && cam.name.contains('Gate')
                              ? Icons.warning_amber_rounded
                              : Icons.videocam_outlined,
                          size: 48,
                          color: _ctrl.unknownAtGate && cam.name.contains('Gate')
                              ? VillaPalette.rose
                              : Colors.white54,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${cam.brand} • ${cam.protocol} (Stream Simulator)',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: VillaPalette.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => setDlg(() => micOn = !micOn),
                        icon: Icon(micOn ? Icons.mic : Icons.mic_off, size: 18),
                        label: Text(micOn ? 'Speaking' : 'Speaker Talk'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          _ctrl.addEvent('Snapshot Saved', cam.name, VillaPalette.primary);
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Snapshot'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _triggerVisitorAlert() {
    _ctrl.triggerUnknownVisitor();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: VillaPalette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: VillaPalette.border),
        ),
        title: const Row(
          children: [
            Icon(Icons.gpp_maybe, color: VillaPalette.rose),
            SizedBox(width: 8),
            Flexible(child: Text('Unknown Visitor')),
          ],
        ),
        content: const Text(
          'Front gate camera found no matching face. The door has been locked automatically. Enroll this face to improve ML accuracy, keep blocked, or allow entry.',
        ),
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () {
              _ctrl.resolveVisitor(mode: 'save');
              Navigator.pop(ctx);
            },
            child: const Text('Save Face'),
          ),
          TextButton(
            onPressed: () {
              _ctrl.resolveVisitor(mode: 'block');
              Navigator.pop(ctx);
            },
            child: const Text('Keep Blocked'),
          ),
          FilledButton(
            onPressed: () {
              _ctrl.resolveVisitor(mode: 'allow');
              Navigator.pop(ctx);
            },
            child: const Text('Allow & Unlock'),
          ),
        ],
      ),
    );
  }

  void _showAddDeviceSheet({String? preselectedRoom}) {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    String room = preselectedRoom ?? 'Living Room';
    String category = 'House';
    String type = 'AC';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: VillaPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connect Any-Brand Device',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Works with RTSP/ONVIF cameras, IR ACs, Matter, and MQTT nodes.',
                style: TextStyle(color: VillaPalette.muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Device name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: brandCtrl,
                decoration: const InputDecoration(labelText: 'Brand (any brand)'),
              ),
              const SizedBox(height: 14),
              const _SectionLabel('Room'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: VillaController.rooms
                    .map((r) => ChoiceChip(
                          label: Text(r),
                          selected: room == r,
                          onSelected: (_) => setSheet(() => room = r),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              const _SectionLabel('Category'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ['Power', 'Water', 'House', 'Camera']
                    .map((c) => ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          onSelected: (_) => setSheet(() {
                            category = c;
                            type = c == 'Camera'
                                ? 'Camera'
                                : c == 'Water'
                                    ? 'Valve'
                                    : c == 'Power'
                                        ? 'Plug'
                                        : 'AC';
                          }),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              const _SectionLabel('Type'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ['AC', 'Camera', 'Light', 'Speaker', 'Plug', 'Valve', 'Sensor']
                    .map((t) => ChoiceChip(
                          label: Text(t),
                          selected: type == t,
                          onSelected: (_) => setSheet(() => type = t),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final n = nameCtrl.text.trim();
                    if (n.isEmpty) return;
                    final b = brandCtrl.text.trim();
                    _ctrl.addDevice(
                      VillaDevice(
                        id: 'd${DateTime.now().millisecondsSinceEpoch}',
                        name: n,
                        room: room,
                        category: category,
                        type: type,
                        brand: b.isEmpty ? 'Generic' : b,
                        protocol: type == 'Camera'
                            ? 'RTSP / ONVIF'
                            : type == 'AC'
                                ? 'IR Blaster / Matter'
                                : 'MQTT',
                        powerWatts: type == 'AC'
                            ? 1100
                            : type == 'Valve'
                                ? 280
                                : type == 'Plug'
                                    ? 200
                                    : type == 'Light'
                                        ? 40
                                        : 10,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add to Villa'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _maxWidth(Widget child) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: child,
        ),
      );

  // --- Tab 1: Overview ---
  Widget _buildOverviewTab() {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, __) => LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final isWide = w >= 740;
          final statCols = isWide ? 4 : (w < 320 ? 1 : 2);
          final roomCols = w >= 920 ? 3 : (w >= 560 ? 2 : 1);

          return _maxWidth(
            ListView(
              padding: EdgeInsets.all(w < 360 ? 12 : 16),
              children: [
                // Executive Hero Card
                Container(
                  padding: EdgeInsets.all(isWide ? 24 : 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D4F4A), Color(0xFF0F2954)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: VillaPalette.primary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusPill(
                            label: _ctrl.gateLocked ? 'GATE LOCKED' : 'GATE OPEN',
                            color: _ctrl.gateLocked
                                ? VillaPalette.emerald
                                : VillaPalette.amber,
                          ),
                          _StatusPill(
                            label: _ctrl.garageOpen ? 'GARAGE OPEN' : 'GARAGE CLOSED',
                            color: _ctrl.garageOpen
                                ? VillaPalette.amber
                                : VillaPalette.sky,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_ctrl.totalPowerKw.toStringAsFixed(2)} kW  •  Air ${_ctrl.airLabel}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'CO2 ${_ctrl.co2} ppm  •  Outdoor AQI ${_ctrl.outdoorAqi}  •  Water ${_ctrl.waterTankPct}%  •  ${_ctrl.activeDeviceCount}/${_ctrl.devices.length} Active',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: VillaPalette.bg,
                            ),
                            onPressed: () {
                              setState(() => _tab = 1);
                              _sendChat('I am going home');
                            },
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text("I'm Going Home"),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _showAddDeviceSheet,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add Device'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _triggerVisitorAlert,
                            icon: const Icon(Icons.security, size: 18),
                            label: const Text('Test Gate Alert'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Live KPI Grid
                GridView.count(
                  crossAxisCount: statCols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 124,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _KpiCard(
                      label: 'Power Load',
                      value: '${_ctrl.totalPowerKw.toStringAsFixed(2)} kW',
                      sub: '${_ctrl.activeDeviceCount} devices active',
                      icon: Icons.bolt,
                      color: VillaPalette.amber,
                    ),
                    _KpiCard(
                      label: 'Water Tank',
                      value: '${_ctrl.waterTankPct}%',
                      sub: 'Soil ${_ctrl.soilMoisturePct}%',
                      icon: Icons.water_drop_outlined,
                      color: VillaPalette.sky,
                    ),
                    _KpiCard(
                      label: 'Indoor Air',
                      value: '${_ctrl.co2} ppm',
                      sub: _ctrl.airLabel,
                      icon: Icons.air,
                      color: _ctrl.airColor,
                    ),
                    _KpiCard(
                      label: 'Cameras',
                      value: '${_ctrl.cameras.length} Live',
                      sub: 'RTSP / ONVIF',
                      icon: Icons.videocam,
                      color: VillaPalette.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const _SectionLabel('Rooms & Zones'),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: roomCols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 152,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: VillaController.rooms.map((room) {
                    final list = _ctrl.devices.where((d) => d.room == room).toList();
                    final onCount = list.where((d) => d.isOn).length;
                    final cams = list.where((d) => d.type == 'Camera').toList();

                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => setState(() {
                          _selectedRoom = room;
                          _selectedCategory = 'All';
                          _tab = 3;
                        }),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: VillaPalette.primary.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(_roomIcon(room), color: VillaPalette.primary, size: 18),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      room,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${_ctrl.roomTemp[room]?.toStringAsFixed(1)}°C',
                                    style: const TextStyle(
                                      color: VillaPalette.muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '$onCount of ${list.length} devices ON',
                                style: const TextStyle(color: VillaPalette.muted, fontSize: 12),
                              ),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (cams.isNotEmpty)
                                    ActionChip(
                                      visualDensity: VisualDensity.compact,
                                      avatar: const Icon(Icons.videocam, size: 14),
                                      label: const Text('Cam', style: TextStyle(fontSize: 11)),
                                      onPressed: () => _openCameraViewer(cams.first),
                                    ),
                                  ActionChip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const Icon(Icons.add, size: 14),
                                    label: const Text('Add', style: TextStyle(fontSize: 11)),
                                    onPressed: () => _showAddDeviceSheet(preselectedRoom: room),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- Tab 2: AI Assistant ---
  Widget _buildAiTab() {
    const prompts = [
      'I am going home',
      'Cool the bedroom to 21',
      'Turn off everything in kitchen',
      'Show garage camera',
      'How much power am I using?',
      'Good night',
    ];

    return _maxWidth(
      LayoutBuilder(
        builder: (context, constraints) {
          final maxBubble = (constraints.maxWidth * 0.80).clamp(220.0, 560.0);
          return Column(
            children: [
              SizedBox(
                height: 50,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  itemCount: prompts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(prompts[i], style: const TextStyle(fontSize: 12)),
                    onPressed: () => _sendChat(prompts[i]),
                  ),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: _ctrl,
                  builder: (_, __) => ListView.builder(
                    controller: _chatScroll,
                    padding: const EdgeInsets.all(14),
                    itemCount: _ctrl.messages.length,
                    itemBuilder: (_, i) {
                      final m = _ctrl.messages[i];
                      return Align(
                        alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          constraints: BoxConstraints(maxWidth: maxBubble),
                          decoration: BoxDecoration(
                            color: m.isUser ? VillaPalette.primary.withValues(alpha: 0.22) : VillaPalette.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: m.isUser
                                  ? VillaPalette.primary.withValues(alpha: 0.45)
                                  : VillaPalette.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.text, style: const TextStyle(height: 1.4)),
                              if (m.actionBadge != null) ...[
                                const SizedBox(height: 8),
                                _StatusPill(label: m.actionBadge!, color: VillaPalette.primary),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: const BoxDecoration(
                  color: VillaPalette.surface,
                  border: Border(top: BorderSide(color: VillaPalette.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chatCtrl,
                        onSubmitted: _sendChat,
                        decoration: InputDecoration(
                          hintText: 'Ask or command any room...',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(color: VillaPalette.border),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () => _sendChat(_chatCtrl.text),
                      icon: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- Tab 3: Cameras & Access ---
  Widget _buildCamerasTab() {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, __) => LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 780 ? 2 : 1;
          final cams = _ctrl.cameras;

          return _maxWidth(
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(
                              _ctrl.gateLocked ? Icons.lock : Icons.lock_open,
                              color: _ctrl.gateLocked ? VillaPalette.emerald : VillaPalette.amber,
                            ),
                            Text(
                              'Gate ${_ctrl.gateLocked ? "Locked" : "Unlocked"}  •  Garage ${_ctrl.garageOpen ? "Open" : "Closed"}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: _triggerVisitorAlert,
                              child: const Text('Simulate Face'),
                            ),
                            FilledButton.tonal(
                              onPressed: _ctrl.toggleGarage,
                              child: Text(_ctrl.garageOpen ? 'Close Garage' : 'Open Garage'),
                            ),
                            FilledButton(
                              onPressed: _ctrl.toggleGate,
                              child: Text(_ctrl.gateLocked ? 'Unlock Gate' : 'Lock Gate'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionLabel('Room Cameras (Tap for Live View & Speaker)'),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 196,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: cams.map((cam) {
                    final isAlert = _ctrl.unknownAtGate && cam.name.contains('Gate');
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openCameraViewer(cam),
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                color: Colors.black,
                                alignment: Alignment.center,
                                child: Icon(
                                  isAlert ? Icons.warning_amber_rounded : Icons.videocam,
                                  size: 42,
                                  color: isAlert ? VillaPalette.rose : VillaPalette.primary,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${cam.name} • ${cam.room}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  _StatusPill(
                                    label: isAlert ? 'ALERT' : 'LIVE',
                                    color: isAlert ? VillaPalette.rose : VillaPalette.emerald,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                const _SectionLabel('Enrolled Faces (ML Dataset)'),
                const SizedBox(height: 8),
                ..._ctrl.knownFaces.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: VillaPalette.primary.withValues(alpha: 0.16),
                          child: const Icon(Icons.face, color: VillaPalette.primary),
                        ),
                        title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${f.role} • ${f.samples} samples', style: const TextStyle(color: VillaPalette.muted)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const _SectionLabel('Security & Activity Log'),
                const SizedBox(height: 8),
                ..._ctrl.events.take(8).map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.circle, size: 10, color: e.color),
                        title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(e.detail, style: const TextStyle(color: VillaPalette.muted)),
                        trailing: Text(e.time, style: const TextStyle(fontSize: 11, color: VillaPalette.muted)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- Tab 4: Devices ---
  Widget _buildDevicesTab() {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, __) {
        final filtered = _ctrl.devices.where((d) {
          final roomOk = _selectedRoom == 'All' || d.room == _selectedRoom;
          final catOk = _selectedCategory == 'All' || d.category == _selectedCategory;
          return roomOk && catOk;
        }).toList();

        return _maxWidth(
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  const Text(
                    'All Connected Devices',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showAddDeviceSheet(
                      preselectedRoom: _selectedRoom == 'All' ? null : _selectedRoom,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Device'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: VillaController.categories
                    .map((c) => ChoiceChip(
                          label: Text(c),
                          selected: _selectedCategory == c,
                          onSelected: (_) => setState(() => _selectedCategory = c),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', ...VillaController.rooms]
                      .map((r) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(r),
                              selected: _selectedRoom == r,
                              onSelected: (_) => setState(() => _selectedRoom = r),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No devices match this filter.'),
                    ),
                  ),
                ),
              ...filtered.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (d.isOn ? VillaPalette.primary : VillaPalette.muted).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _deviceIcon(d.type),
                          color: d.isOn ? VillaPalette.primary : VillaPalette.muted,
                          size: 20,
                        ),
                      ),
                      title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${d.room} • ${d.category} • ${d.brand} (${d.protocol})',
                        style: const TextStyle(color: VillaPalette.muted, fontSize: 12),
                      ),
                      onTap: d.type == 'Camera' ? () => _openCameraViewer(d) : null,
                      trailing: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 2,
                        children: [
                          Switch(
                            value: d.isOn,
                            onChanged: (v) => _ctrl.toggleDevice(d, v),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 19, color: VillaPalette.muted),
                            onPressed: () => _ctrl.removeDevice(d.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 820;
    final pages = [
      _buildOverviewTab(),
      _buildAiTab(),
      _buildCamerasTab(),
      _buildDevicesTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.villa_outlined, color: VillaPalette.primary, size: 22),
            SizedBox(width: 8),
            Text('Smart Villa OS', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: _StatusPill(label: 'SIMULATOR LIVE', color: VillaPalette.primary),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                ListenableBuilder(
                  listenable: _ctrl,
                  builder: (_, __) => NavigationRail(
                    selectedIndex: _tab,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    destinations: [
                      const NavigationRailDestination(
                        icon: Icon(Icons.home_outlined),
                        label: Text('Home'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.auto_awesome_outlined),
                        label: Text('AI Chat'),
                      ),
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: _ctrl.unknownAtGate,
                          child: const Icon(Icons.videocam_outlined),
                        ),
                        label: const Text('Cameras'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.devices_other),
                        label: Text('Devices'),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
                  ),
                ),
              ],
            )
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
            ),
      bottomNavigationBar: isWide
          ? null
          : ListenableBuilder(
              listenable: _ctrl,
              builder: (_, __) => NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.auto_awesome_outlined),
                    label: 'AI Chat',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: _ctrl.unknownAtGate,
                      child: const Icon(Icons.videocam_outlined),
                    ),
                    label: 'Cameras',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.devices_other),
                    label: 'Devices',
                  ),
                ],
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable UI Components
// ---------------------------------------------------------------------------
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: VillaPalette.muted,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: VillaPalette.muted),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(icon, color: color, size: 18),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
