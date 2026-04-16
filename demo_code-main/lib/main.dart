import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// =========================================================================================
// [KHO TRANH] - PART 1: INHERITED WIDGET (Slides 28-29)
// =========================================================================================
class CosmicTheme extends InheritedWidget {
  final Color primaryEnergy;
  const CosmicTheme({super.key, required this.primaryEnergy, required super.child});

  static CosmicTheme? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CosmicTheme>();

  @override
  bool updateShouldNotify(CosmicTheme oldWidget) => oldWidget.primaryEnergy != primaryEnergy;
}

// =========================================================================================
// [HOANG] - PART 2: MANAGING APP STATE (Slides 26-27)
// =========================================================================================
class GalaxyControl extends ChangeNotifier {
  bool _isAstronautLogged = false;
  bool get isAstronautLogged => _isAstronautLogged;

  final List<String> _favoritePlanets = [];
  List<String> get favoritePlanets => _favoritePlanets;

  void launchMission() {
    _isAstronautLogged = true;
    notifyListeners();
  }

  void abortMission() {
    _isAstronautLogged = false;
    _favoritePlanets.clear();
    notifyListeners();
  }

  void toggleFavorite(String planetId) {
    if (_favoritePlanets.contains(planetId)) {
      _favoritePlanets.remove(planetId);
    } else {
      _favoritePlanets.add(planetId);
    }
    notifyListeners();
  }
}

// =========================================================================================
// [DUC ANH] - PART 3: IMPLEMENTING ROUTE HANDLING & NAVIGATOR 2.0 (Slides 24-25)
// =========================================================================================
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GalaxyControl(),
      child: const CosmicTheme(
        primaryEnergy: Colors.cyanAccent,
        child: GalaxyApp(),
      ),
    ),
  );
}

class GalaxyApp extends StatelessWidget {
  const GalaxyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF020408),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyanAccent, brightness: Brightness.dark),
      ),
      // Navigator 2.0 Logic
      home: Consumer<GalaxyControl>(
        builder: (context, control, child) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            switchInCurve: Curves.easeInOutCubic,
            child: control.isAstronautLogged ? const CommandDeck() : const StarGate(),
          );
        },
      ),
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '');
        if (uri.pathSegments.length == 2 && uri.pathSegments.first == 'planet') {
          final planetId = uri.pathSegments[1];
          return MaterialPageRoute(builder: (_) => PlanetDetailPage(planetId: planetId));
        }
        return MaterialPageRoute(builder: (_) => const UnknownSector());
      },
    );
  }
}

// =========================================================================================
// [KHO TRANH & HOANG] - PART 4: STATEFUL VS STATELESS & SETSTATE (Slides 26-29)
// =========================================================================================
class StarGate extends StatefulWidget {
  const StarGate({super.key});
  @override
  State<StarGate> createState() => _StarGateState();
}

class _StarGateState extends State<StarGate> {
  bool _isWarping = false;

  @override
  Widget build(BuildContext context) {
    final themeColor = CosmicTheme.of(context)?.primaryEnergy ?? Colors.blue;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [themeColor.withOpacity(0.2), Colors.transparent],
            radius: 1.5,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(seconds: 2),
                builder: (context, double value, child) => Opacity(
                  opacity: value,
                  child: Icon(Icons.rocket_launch_rounded, size: 120, color: themeColor),
                ),
              ),
              const SizedBox(height: 30),
              const Text("GALAXY STATION",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 4)),
              const SizedBox(height: 10),
              Text("System Status: Ready", style: TextStyle(color: Colors.white.withOpacity(0.5))),
              const SizedBox(height: 60),

              _isWarping
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                  shape: StadiumBorder(),
                  elevation: 20,
                  shadowColor: themeColor.withOpacity(0.5),
                ),
                onPressed: () async {
                  setState(() => _isWarping = true);
                  await Future.delayed(const Duration(seconds: 2));
                  if (mounted) context.read<GalaxyControl>().launchMission();
                },
                child: const Text("INITIALIZE WARP", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================================
// [GO] - PART 5: COMBINING NAVIGATION & STATE (Slides 30-31)
// =========================================================================================
class CommandDeck extends StatelessWidget {
  const CommandDeck({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("COMMAND CENTER", style: TextStyle(fontSize: 16, letterSpacing: 2)),
        actions: [
          IconButton(
            onPressed: () => context.read<GalaxyControl>().abortMission(),
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Consumer<GalaxyControl>(
              builder: (_, control, __) => Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(backgroundColor: Colors.cyanAccent, child: Icon(Icons.public, color: Colors.black)),
                    SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("MISSION PROGRESS", style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text("${control.favoritePlanets.length} Planets Controlled",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text("NAVIGATION MODULES", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
            const SizedBox(height: 20),

            // CLEAR NAVIGATION BUTTONS
            _navTile(
              context,
              title: "Standard Scan",
              subtitle: "Navigator.push()",
              icon: Icons.explore_outlined,
              color: Colors.blueAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MarsPage())),
            ),
            _navTile(
              context,
              title: "Deep Link Protocol",
              subtitle: "Navigator.pushNamed('/planet/X')",
              icon: Icons.biotech_outlined,
              color: Colors.purpleAccent,
              onTap: () => Navigator.pushNamed(context, '/planet/Saturn-V'),
            ),
            _navTile(
              context,
              title: "Dimensional Jump",
              subtitle: "Navigator.pushReplacement()",
              icon: Icons.auto_awesome_motion,
              color: Colors.orangeAccent,
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BlackHolePage())),
            ),
            _navTile(
              context,
              title: "Exit Hatch",
              subtitle: "Navigator.maybePop()",
              icon: Icons.exit_to_app_rounded,
              color: Colors.redAccent,
              onTap: () async {
                bool canPop = await Navigator.maybePop(context);
                if (!canPop && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.redAccent,
                      content: Text("SYSTEM ERROR: CANNOT EXIT MOTHER SHIP"),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _navTile(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 30),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class PlanetDetailPage extends StatelessWidget {
  final String planetId;
  const PlanetDetailPage({super.key, required this.planetId});

  @override
  Widget build(BuildContext context) {
    final isFav = context.select<GalaxyControl, bool>((c) => c.favoritePlanets.contains(planetId));

    return Scaffold(
      appBar: AppBar(title: Text("SECTOR: $planetId")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.language, size: 100, color: Colors.cyanAccent.withOpacity(0.5)),
            const SizedBox(height: 40),
            Text("DATA LINK ESTABLISHED", style: TextStyle(letterSpacing: 2, color: Colors.grey)),
            Text(planetId, style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
            const SizedBox(height: 60),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isFav ? Colors.transparent : Colors.cyanAccent,
                foregroundColor: isFav ? Colors.cyanAccent : Colors.black,
                side: isFav ? BorderSide(color: Colors.cyanAccent) : null,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              icon: Icon(isFav ? Icons.verified_user : Icons.add_moderator),
              label: Text(isFav ? "PLANET CONTROLLED" : "ESTABLISH CONTROL"),
              onPressed: () => context.read<GalaxyControl>().toggleFavorite(planetId),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Placeholder Pages (Simplified for Demo) ---
class MarsPage extends StatelessWidget { const MarsPage({super.key}); @override Widget build(BuildContext context) => Scaffold(backgroundColor: Color(0xFF1A0A05), appBar: AppBar(title: Text("MARS SCAN")), body: Center(child: Icon(Icons.warning_amber_rounded, size: 80, color: Colors.orange))); }
class BlackHolePage extends StatelessWidget { const BlackHolePage({super.key}); @override Widget build(BuildContext context) => Scaffold(backgroundColor: Colors.black, body: Center(child: Text("EVENT HORIZON - NO RETURN", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))); }
class UnknownSector extends StatelessWidget { const UnknownSector({super.key}); @override Widget build(BuildContext context) => Scaffold(body: Center(child: Text("404 - LOST IN SPACE"))); }