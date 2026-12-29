import 'package:flutter/material.dart';

void main() => runApp(const ProfileCardApp());

class ProfileCardApp extends StatefulWidget {
  const ProfileCardApp({super.key});

  @override
  State<ProfileCardApp> createState() => _ProfileCardAppState();
}

class _ProfileCardAppState extends State<ProfileCardApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Digital ID',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Student Digital ID'),
          actions: [
            Row(
              children: [
                Icon(isDark ? Icons.dark_mode : Icons.light_mode, size: 18),
                Switch(
                  value: isDark,
                  onChanged: (v) => setState(
                    () => _themeMode = v ? ThemeMode.dark : ThemeMode.light,
                  ),
                ),
              ],
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 44,
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            child: const Text(
                              'OQ',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Odewale Quyum',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Matric: 25/10MSC128 • Computer Science • 300L',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Mobile app development student focused on clean UI layouts and responsive Flutter interfaces.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.email_outlined),
                          title: Text('Email'),
                          subtitle: Text('odewalequyum573@gmail.com'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.phone_outlined),
                          title: Text('Phone'),
                          subtitle: Text('+234 800 000 0000'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.code),
                          title: Text('GitHub'),
                          subtitle: Text('github.com/odewalequyum'),
                        ),
                      ],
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
