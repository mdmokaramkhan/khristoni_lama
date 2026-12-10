import 'package:material_ui/material_ui.dart';

import '../song.dart';

/// Text from the songbook's copyright page (Bagra or Copyright.pdf).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: [
          Center(child: ClipOval(child: Image.asset('assets/logo.png', width: 140, height: 140))),
          const SizedBox(height: 16),
          Center(child: Text('Khristoni Lama', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(height: 24),
          Text('Uchoi Rchahmung Boi', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Bó rchahmung boi khe chini któthe Isor no bajuye rchahnani khaiye sei.\n\n'
            'Uchoini rchahmung boi snamo bosi gona\n'
            '1st Edition – 2019\n'
            '2nd Edition – 2024\n\n'
            'Bó rchahmung boini bagra khe UCYF mthohrao sei.',
            style: text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 20),
          Text('“${defaultVerse.text}”', style: text.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.5)),
          Text('(${defaultVerse.ref})', style: text.bodyMedium),
          const SizedBox(height: 24),
          Text('Copyright © 2024 by Uchoi Christian Youth Fellowship', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
