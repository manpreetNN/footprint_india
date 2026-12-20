import 'package:flutter/material.dart';
import 'package:footprint_india_client/footprint_india_client.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'app_prefs.dart';
import 'app_theme.dart';
import 'client.dart';
import 'screens/explore_screen.dart';
import 'screens/log_screen.dart';
import 'screens/passport_screen.dart';
import 'screens/settings_screen.dart';

const appLanguages = [
  ('English', 'English'),
  ('हिन्दी', 'Hindi'),
  ('বাংলা', 'Bengali'),
  ('ગુજરાતી', 'Gujarati'),
  ('ಕನ್ನಡ', 'Kannada'),
  ('മലയാളം', 'Malayalam'),
  ('मराठी', 'Marathi'),
  ('ਪੰਜਾਬੀ', 'Punjabi'),
  ('தமிழ்', 'Tamil'),
  ('తెలుగు', 'Telugu'),
];

class FootprintIndiaApp extends StatefulWidget {
  const FootprintIndiaApp({super.key});

  @override
  State<FootprintIndiaApp> createState() => _FootprintIndiaAppState();
}

class _FootprintIndiaAppState extends State<FootprintIndiaApp> {
  late final Future<AppPrefs> _prefs = AppPrefs.load();
  String _language = 'English';
  String _themeMode = 'dark';
  double _readingScale = 1;
  bool _ready = false;
  bool _languageChosen = false;
  bool _welcomeDone = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppPrefs>(
      future: _prefs,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: Text('Could not load preferences: ${snapshot.error}'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return MaterialApp(
            theme: AppTheme.build(Brightness.dark),
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final prefs = snapshot.data!;
        if (!_ready) {
          _language = prefs.language;
          _themeMode = prefs.themeMode;
          _readingScale = prefs.readingScale;
          _languageChosen = prefs.onboardingComplete;
          _welcomeDone = prefs.onboardingComplete;
          _ready = true;
        }

        return MaterialApp(
          title: 'Footprint India',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(Brightness.light),
          darkTheme: AppTheme.build(Brightness.dark),
          themeMode: switch (_themeMode) {
            'light' => ThemeMode.light,
            'system' => ThemeMode.system,
            _ => ThemeMode.dark,
          },
          home: !_languageChosen
              ? LanguageSelectionScreen(
                  onContinue: (language) async {
                    await prefs.setLanguage(language);
                    setState(() {
                      _language = language;
                      _languageChosen = true;
                    });
                  },
                )
              : !_welcomeDone
              ? WelcomeScreen(
                  language: _language,
                  onGuest: () async {
                    await prefs.getOrCreateGuestId();
                    await prefs.setOnboardingComplete();
                    setState(() => _welcomeDone = true);
                  },
                )
              : MainShell(
                  prefs: prefs,
                  language: _language,
                  readingScale: _readingScale,
                  themeMode: _themeMode,
                  onSignedOut: () => setState(() => _welcomeDone = false),
                  onLanguageChanged: (value) async {
                    await prefs.setLanguage(value);
                    setState(() => _language = value);
                  },
                  onThemeChanged: (value) async {
                    await prefs.setThemeMode(value);
                    setState(() => _themeMode = value);
                  },
                  onReadingScaleChanged: (value) async {
                    await prefs.setReadingScale(value);
                    setState(() => _readingScale = value);
                  },
                ),
        );
      },
    );
  }
}

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key, required this.onContinue});
  final ValueChanged<String> onContinue;

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final columns = size.width >= 700 ? 3 : 2;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A story of India, in your language',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose a language to begin exploring.',
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: .65),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: GridView.builder(
                      itemCount: appLanguages.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.65,
                      ),
                      itemBuilder: (context, index) {
                        final item = appLanguages[index];
                        final selected = index == _selected;
                        return InkWell(
                          onTap: () => setState(() => _selected = index),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primary.withValues(alpha: .12)
                                  : Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).dividerColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.$1,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(item.$2),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Text(
                    'Namaste • வணக்கம் • ನಮಸ್ಕಾರ • নমস্কার',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () =>
                          widget.onContinue(appLanguages[_selected].$2),
                      child: const Text('Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.language,
    required this.onGuest,
  });
  final String language;
  final VoidCallback onGuest;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _showSignIn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: _showSignIn
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Welcome back',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 20),
                        SignInWidget(
                          client: client,
                          onAuthenticated: widget.onGuest,
                          onError: (error) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Sign-in failed: $error')),
                            );
                          },
                        ),
                        TextButton(
                          onPressed: () => setState(() => _showSignIn = false),
                          child: const Text('Back'),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          child: const Icon(
                            Icons.explore,
                            color: Colors.white,
                            size: 44,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'FOOTPRINT',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'India',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Where every journey becomes an inheritance.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 36),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: widget.onGuest,
                            child: const Text('Continue as Guest'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => setState(() => _showSignIn = true),
                            child: const Text('Sign In / Create Account'),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.prefs,
    required this.language,
    required this.readingScale,
    required this.themeMode,
    required this.onSignedOut,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onReadingScaleChanged,
  });
  final AppPrefs prefs;
  final String language;
  final double readingScale;
  final String themeMode;
  final VoidCallback onSignedOut;
  final Future<void> Function(String) onLanguageChanged;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<double> onReadingScaleChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  String? _ownerId;
  PlaceReport? _report;
  bool _loading = true;
  String? _error;
  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _ownerId = await widget.prefs.getOrCreateGuestId();
    await _loadReport(null);
  }

  Future<void> _loadReport(String? placeName) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ownerId = _ownerId ?? 'guest_unknown';
      final report = placeName == null || placeName.trim().isEmpty
          ? await _loadCurrentLocationReport(ownerId)
          : await client.place.exploreLocation(
              placeName,
              widget.language,
              ownerId,
            );
      final bookmarks = await client.place.getUserLogs(
        ownerId,
        true,
      );
      if (!mounted) return;
      setState(() {
        _report = report;
        _bookmarked = bookmarks.any(
          (log) => log.placeReportId == report.id,
        );
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  Future<PlaceReport> _loadCurrentLocationReport(String ownerId) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Location services are turned off.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError(
        'Location permission was denied. Allow location access in your device or browser settings, or search for a place.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return client.place.exploreCoordinates(
      position.latitude,
      position.longitude,
      widget.language,
      ownerId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final content = [
      ExploreScreen(
        report: _report,
        loading: _loading,
        error: _error,
        language: widget.language,
        readingScale: widget.readingScale,
        isBookmarked: _bookmarked,
        onRetry: () => _loadReport(null),
        onSearch: _loadReport,
        onBookmark: _toggleBookmark,
        onOpenLog: () => setState(() => _tab = 1),
      ),
      LogScreen(
        ownerId: _ownerId ?? '',
        onOpen: (report) {
          setState(() => _tab = 0);
          _loadReport(report.normalizedName);
        },
      ),
      PassportScreen(ownerId: _ownerId ?? ''),
      SettingsScreen(
        language: widget.language,
        themeMode: widget.themeMode,
        readingScale: widget.readingScale,
        isAuthenticated: client.auth.isAuthenticated,
        onSignOut: _confirmSignOut,
        onLanguageChanged: (language) async {
          await widget.onLanguageChanged(language);
          await _loadReport(_report?.normalizedName);
        },
        onThemeChanged: widget.onThemeChanged,
        onReadingScaleChanged: widget.onReadingScaleChanged,
      ),
    ];

    return Scaffold(
      drawer: wide ? null : _buildDrawer(),
      body: Row(
        children: [
          if (wide) _buildRail(),
          if (wide) const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(index: _tab, children: content),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (index) => setState(() => _tab = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  label: 'Explore',
                ),
                NavigationDestination(icon: Icon(Icons.history), label: 'Log'),
                NavigationDestination(
                  icon: Icon(Icons.badge_outlined),
                  label: 'Passport',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  label: 'Settings',
                ),
              ],
            ),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will be signed out on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (shouldSignOut != true) return;

    try {
      await client.auth.signOutDevice();
      if (mounted) widget.onSignedOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not log out: $error')),
      );
    }
  }

  Future<void> _toggleBookmark() async {
    final reportId = _report?.id;
    if (reportId == null) return;
    try {
      final result = await client.place.toggleBookmark(
        _ownerId ?? '',
        reportId,
      );
      if (mounted && result != null) {
        setState(() => _bookmarked = result.isBookmarked);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save bookmark: $error')),
        );
      }
    }
  }

  Widget _buildRail() {
    const destinations = [
      (Icons.explore_outlined, Icons.explore, 'Explore'),
      (Icons.history_outlined, Icons.history, 'Log'),
      (Icons.badge_outlined, Icons.badge, 'Passport'),
      (Icons.settings_outlined, Icons.settings, 'Settings'),
    ];
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          const SizedBox(height: 18),
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: const Icon(Icons.explore, color: Colors.white),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < destinations.length; i++)
            IconButton(
              tooltip: destinations[i].$3,
              onPressed: () => setState(() => _tab = i),
              color: _tab == i ? Theme.of(context).colorScheme.primary : null,
              icon: Icon(_tab == i ? destinations[i].$2 : destinations[i].$1),
            ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    const items = [
      (Icons.explore_outlined, 'Explore Places'),
      (Icons.history_outlined, 'Exploration Log'),
      (Icons.bookmark_outline, 'Saved Bookmarks'),
      (Icons.badge_outlined, 'India Heritage Passport'),
      (Icons.settings_outlined, 'Settings'),
    ];
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: const Text('Guest Explorer'),
              subtitle: Text(
                _ownerId ?? 'Exploration history stays on this device',
              ),
            ),
            const Divider(),
            for (var i = 0; i < items.length; i++)
              ListTile(
                leading: Icon(items[i].$1),
                title: Text(items[i].$2),
                selected:
                    _tab ==
                    (i == 2
                        ? 1
                        : i > 2
                        ? i - 1
                        : i),
                onTap: () {
                  Navigator.pop(context);
                  setState(
                    () => _tab = i == 2
                        ? 1
                        : i > 2
                        ? i - 1
                        : i,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
