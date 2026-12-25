import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../progress/progress.dart';
import '../ui/widgets.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.app;
    final progress = app.progress;
    final s = progress.settings;

    void update(VoidCallback change) {
      change();
      app.audio
        ..enabled = s.sound
        ..volume = s.volume;
      progress.save();
    }

    Widget toggle(String title, String subtitle, bool value, ValueChanged<bool> onChanged,
            {Key? key}) =>
        SwitchListTile(
          key: key,
          value: value,
          onChanged: (v) => update(() => onChanged(v)),
          activeThumbColor: p.moss,
          title: Text(title, style: context.text.titleMedium),
          subtitle: Text(subtitle, style: context.text.bodySmall),
        );

    return Scaffold(
      backgroundColor: p.paper,
      appBar: AppBar(title: Text('Settings', style: context.text.titleLarge)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: Gap.m),
        children: [
          Readable(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Section('Learning'),
                ListTile(
                  title: Text('Daily goal', style: context.text.titleMedium),
                  subtitle: Text('A small goal you can meet on busy days', style: context.text.bodySmall),
                  trailing: DropdownButton<int>(
                    value: const [5, 10, 15, 20, 30].contains(s.dailyMinutes) ? s.dailyMinutes : 10,
                    underline: const SizedBox(),
                    items: [
                      for (final m in const [5, 10, 15, 20, 30]) DropdownMenuItem(value: m, child: Text('$m min')),
                    ],
                    onChanged: (v) => update(() => s.dailyMinutes = v ?? 10),
                  ),
                ),
                ListTile(
                  title: Text('My instrument', style: context.text.titleMedium),
                  trailing: DropdownButton<Instrument>(
                    value: s.instrument,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: Instrument.none, child: Text('Screen only')),
                      DropdownMenuItem(value: Instrument.digital, child: Text('Digital')),
                      DropdownMenuItem(value: Instrument.acoustic, child: Text('Acoustic')),
                    ],
                    onChanged: (v) => update(() => s.instrument = v ?? Instrument.none),
                  ),
                ),
                toggle('Note names on keys', 'Letters on the on-screen keyboard', s.showLabels,
                    (v) => s.showLabels = v,
                    key: const Key('labels-toggle')),
                ListTile(
                  title: Text('Hand', style: context.text.titleMedium),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: SegmentedButton<Handedness>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: Handedness.right, label: Text('Right-handed')),
                        ButtonSegment(value: Handedness.left, label: Text('Left-handed')),
                      ],
                      selected: {s.handedness},
                      onSelectionChanged: (v) => update(() => s.handedness = v.first),
                    ),
                  ),
                ),
                const _Section('Sound'),
                toggle('Sound', 'Piano notes, metronome and chimes', s.sound, (v) => s.sound = v),
                ListTile(
                  title: Text('Volume', style: context.text.titleMedium),
                  subtitle: Slider(
                    value: s.volume.clamp(0.0, 1.0),
                    activeColor: p.moss,
                    onChanged: s.sound ? (v) => update(() => s.volume = v) : null,
                    onChangeEnd: (_) => app.audio.noteOn(60),
                  ),
                ),
                const _Section('Look'),
                ListTile(
                  title: Text('Theme', style: context.text.titleMedium),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: SegmentedButton<ThemePref>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: ThemePref.system, label: Text('Auto')),
                        ButtonSegment(value: ThemePref.light, label: Text('Light')),
                        ButtonSegment(value: ThemePref.dark, label: Text('Dark')),
                      ],
                      selected: {s.theme},
                      onSelectionChanged: (v) => update(() => s.theme = v.first),
                    ),
                  ),
                ),
                const _Section('Computer keyboard'),
                const _KeyboardHelp(),
                const _Section('Your data'),
                ListTile(
                  leading: Icon(Icons.download_rounded, color: p.inkSoft),
                  title: Text('Copy a backup', style: context.text.titleMedium),
                  subtitle: Text('Everything is stored on this device. Keep a copy to move it.',
                      style: context.text.bodySmall),
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: progress.export()));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Backup copied to the clipboard')));
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.upload_rounded, color: p.inkSoft),
                  title: Text('Restore a backup', style: context.text.titleMedium),
                  onTap: () => _restore(context),
                ),
                ListTile(
                  key: const Key('reset-progress'),
                  leading: Icon(Icons.delete_outline_rounded, color: p.clay),
                  title: Text('Start over', style: context.text.titleMedium!.copyWith(color: p.clay)),
                  subtitle: Text('Deletes all progress on this device', style: context.text.bodySmall),
                  onTap: () => _reset(context),
                ),
                const _Section('About'),
                ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: p.inkSoft),
                  title: Text('About Learn Piano', style: context.text.titleMedium),
                  subtitle: Text('Credits and licenses', style: context.text.bodySmall),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
                ),
                const SizedBox(height: Gap.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.palette.surface,
        title: const Text('Restore a backup'),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(hintText: 'Paste your backup here'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restore')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final done = await context.app.progress.import(controller.text);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(done ? 'Backup restored' : 'That doesn\'t look like a backup')));
    }
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.palette.surface,
        title: const Text('Start over?'),
        content: const Text(
            'This deletes your lessons, stars, reviews and streak on this device. It can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Delete everything', style: TextStyle(color: ctx.palette.clay))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final nav = Navigator.of(context);
      await context.app.progress.reset();
      nav.popUntil((r) => r.isFirst);
    }
  }
}

class _KeyboardHelp extends StatelessWidget {
  const _KeyboardHelp();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget row(String keys, String what) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 150,
                child: Text(keys, style: context.text.labelLarge!.copyWith(fontFamily: 'monospace')),
              ),
              Expanded(child: Text(what, style: context.text.bodyMedium!.copyWith(color: p.inkSoft))),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.l),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row('A S D F G H J K L ;', 'White keys, from C'),
            row('W E   T Y U   O P', 'Black keys'),
            row('Space / Enter', 'Check, Next'),
            row('1 2 3 4', 'Pick an answer'),
            row('Space', 'Tap a rhythm'),
            row('Esc', 'Go back'),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.xl, Gap.l, Gap.s),
        child: Text(title.toUpperCase(), style: context.text.labelMedium!.copyWith(color: context.palette.moss)),
      );
}
