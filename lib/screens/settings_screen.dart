import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../app/theme.dart';
import '../input/mic_input.dart';
import '../input/midi_input.dart';
import '../input/note_input.dart';
import '../input/pitch.dart';
import '../music/theory.dart';
import '../progress/progress.dart';
import '../sync/api.dart';
import '../sync/sync_service.dart';
import '../ui/widgets.dart';
import 'about_screen.dart';
import 'account_screen.dart';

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
                if (app.sync != null) _AccountSection(app.sync!),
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
                const _Section('Input'),
                const _InputSettings(),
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
                  subtitle: Text(
                      app.sync?.signedIn == true
                          ? 'Saved on this device and in your account. A copy is handy too.'
                          : 'Everything is stored on this device. Keep a copy to move it.',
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
                  subtitle: Text(
                      app.sync?.signedIn == true
                          ? 'Deletes all progress on this device and in your account'
                          : 'Deletes all progress on this device',
                      style: context.text.bodySmall),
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
        content: Text(context.app.sync?.signedIn == true
            ? 'This deletes your lessons, stars, reviews and streak on this device and in your account, on every device you use. It can\'t be undone.'
            : 'This deletes your lessons, stars, reviews and streak on this device. It can\'t be undone.'),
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

class _InputSettings extends StatefulWidget {
  const _InputSettings();

  @override
  State<_InputSettings> createState() => _InputSettingsState();
}

class _InputSettingsState extends State<_InputSettings> {
  @override
  void initState() {
    super.initState();
    MidiInput.instance.start();
    MicInput.instance.restore();
  }

  String _name(int midi) {
    try {
      return Pitch.fromMidi(midi).display;
    } catch (_) {
      return '$midi';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final midi = MidiInput.instance;
    final mic = MicInput.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([midi, mic]),
      builder: (context, _) {
        final small = context.text.bodySmall!.copyWith(color: p.inkSoft);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              key: const Key('midi-status'),
              leading: Icon(Icons.piano_rounded, color: p.inkSoft),
              title: Text('MIDI keyboard', style: context.text.titleMedium),
              subtitle: Text(
                midi.error ??
                    (!midi.started
                        ? 'Not started'
                        : midi.devices.isEmpty
                            ? 'No device found. Plug in a keyboard (USB) and it connects by itself.'
                            : 'Connected automatically. Last note: ${midi.lastNote == null ? '-' : _name(midi.lastNote!)}'),
                style: context.text.bodySmall,
              ),
              trailing: IconButton(
                tooltip: 'Look again',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => midi.started ? midi.refresh() : midi.start(),
              ),
            ),
            for (final d in midi.devices)
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.l * 2, 0, Gap.l, Gap.s),
                child: Row(children: [
                  Icon(d.connected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      size: 18, color: d.connected ? p.moss : p.inkSoft),
                  const SizedBox(width: Gap.s),
                  Expanded(child: Text(d.name, style: context.text.bodyMedium)),
                ]),
              ),
            SwitchListTile(
              key: const Key('midi-echo-toggle'),
              value: NoteInput.instance.echoMidi,
              onChanged: (v) => midi.setEcho(v),
              activeThumbColor: p.moss,
              title: Text('Play MIDI notes through the app', style: context.text.titleMedium),
              subtitle: Text('Turn on for silent controllers; leave off if your piano makes its own sound',
                  style: context.text.bodySmall),
            ),
            SwitchListTile(
              key: const Key('mic-toggle'),
              value: mic.enabled,
              onChanged: (v) => mic.setEnabled(v),
              activeThumbColor: p.moss,
              title: Text('Listen with the microphone', style: context.text.titleMedium),
              subtitle: Text(
                  mic.error ??
                      'For acoustic pianos. Hears one note at a time (not chords), C2 to C7. '
                          'Works best in a quiet room with the device near the piano.',
                  style: context.text.bodySmall),
            ),
            if (mic.enabled && mic.listening)
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
                child: Panel(child: _MicMeter(mic: mic, name: _name)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 0),
              child: Text(
                'Latency: MIDI is near instant. The microphone needs about a tenth of a second '
                'to recognise a note, so very fast passages may be missed. Bluetooth MIDI adds a little delay.',
                style: small,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MicMeter extends StatelessWidget {
  const _MicMeter({required this.mic, required this.name});
  final MicInput mic;
  final String Function(int) name;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hz = mic.hz;
    final heard = hz > 0 ? hzToMidi(hz).round() : null;
    final cents = hz > 0 ? centsOff(hz) : 0.0;
    final inTune = cents.abs() <= 10;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(heard == null ? '...' : name(heard), key: const Key('mic-note'), style: context.text.headlineSmall),
          const SizedBox(width: Gap.m),
          Expanded(
            child: Text(
              heard == null
                  ? 'Play a single note'
                  : '${hz.toStringAsFixed(1)} Hz  ${cents >= 0 ? '+' : ''}${cents.toStringAsFixed(0)} cents'
                      '${inTune ? '  in tune' : cents > 0 ? '  a little sharp' : '  a little flat'}',
              style: context.text.bodyMedium!.copyWith(color: p.inkSoft),
            ),
          ),
        ]),
        const SizedBox(height: Gap.s),
        // Tuning check: needle from -50 to +50 cents.
        LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final x = (w / 2 + cents / 50 * (w / 2)).clamp(0.0, w - 4);
          return SizedBox(
            height: 14,
            child: Stack(children: [
              Positioned.fill(
                  child: Center(child: Container(height: 2, color: p.inkSoft.withValues(alpha: 0.3)))),
              Positioned(left: w / 2 - 1, top: 0, bottom: 0, child: Container(width: 2, color: p.inkSoft)),
              if (heard != null)
                Positioned(
                    left: x,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 4, color: inTune ? p.moss : p.amber)),
            ]),
          );
        }),
        const SizedBox(height: Gap.s),
        LinearProgressIndicator(value: (mic.level * 8).clamp(0.0, 1.0), color: p.moss, minHeight: 3),
      ],
    );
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

/// Logged out: an invitation to save progress to an account. Logged in: the
/// account, whether it's up to date, and ways to log out or delete it.
class _AccountSection extends StatelessWidget {
  const _AccountSection(this.sync);
  final SyncService sync;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final p = context.palette;
        if (!sync.signedIn) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Section('Account'),
              ListTile(
                key: const Key('account-create'),
                leading: Icon(Icons.cloud_upload_outlined, color: p.moss),
                title: Text('Save your progress to an account', style: context.text.titleMedium),
                subtitle: Text('Then carry on from the web or another phone',
                    style: context.text.bodySmall),
                onTap: () => _open(context, create: true),
              ),
              ListTile(
                key: const Key('account-login'),
                leading: Icon(Icons.login_rounded, color: p.inkSoft),
                title: Text('Log in', style: context.text.titleMedium),
                onTap: () => _open(context, create: false),
              ),
            ],
          );
        }
        final (status, icon, color) = switch (sync.state) {
          SyncState.syncing => ('Saving to your account…', Icons.sync_rounded, p.inkSoft),
          SyncState.offline => (
              'Saved on this device. It goes to your account when you\'re back online.',
              Icons.cloud_off_rounded,
              p.amber
            ),
          SyncState.needsLogin => (
              'Log in again to keep saving to your account.',
              Icons.cloud_off_rounded,
              p.clay
            ),
          SyncState.error => (
              sync.message ?? 'Couldn\'t save to your account.',
              Icons.error_outline_rounded,
              p.clay
            ),
          _ => (
              sync.lastSynced == null ? 'Saved to your account' : 'Saved to your account ${_ago(sync.lastSynced!)}',
              Icons.cloud_done_outlined,
              p.moss
            ),
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Section('Account'),
            ListTile(
              key: const Key('account-status'),
              leading: Icon(icon, color: color),
              title: Text(sync.email ?? '', style: context.text.titleMedium),
              subtitle: Text(status, style: context.text.bodySmall),
              trailing: sync.state == SyncState.needsLogin
                  ? TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => AccountScreen(createAccount: false, email: sync.email))),
                      child: const Text('Log in'))
                  : IconButton(
                      tooltip: 'Save now',
                      icon: Icon(Icons.refresh_rounded, color: p.inkSoft),
                      onPressed: sync.state == SyncState.syncing ? null : sync.syncNow,
                    ),
            ),
            ListTile(
              key: const Key('account-logout'),
              leading: Icon(Icons.logout_rounded, color: p.inkSoft),
              title: Text('Log out', style: context.text.titleMedium),
              subtitle: Text('Your progress stays in your account', style: context.text.bodySmall),
              onTap: () => _logOut(context),
            ),
            ListTile(
              key: const Key('account-delete'),
              leading: Icon(Icons.person_remove_outlined, color: p.clay),
              title: Text('Delete account', style: context.text.titleMedium!.copyWith(color: p.clay)),
              subtitle: Text('Removes your account and its saved progress from the server',
                  style: context.text.bodySmall),
              onTap: () => _delete(context),
            ),
          ],
        );
      },
    );
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }

  Future<void> _open(BuildContext context, {required bool create}) async {
    final ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => AccountScreen(createAccount: create)));
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(create ? 'Account created. Your progress is saved.' : 'Logged in. Your progress is back.')));
    }
  }

  Future<void> _logOut(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await sync.logOut()) {
      messenger.showSnackBar(const SnackBar(content: Text('Logged out. Your progress is safe in your account.')));
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    if (!context.mounted) return;
    final force = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.palette.surface,
        title: const Text('Log out anyway?'),
        content: const Text(
            'Your latest progress hasn\'t reached your account yet, because the server can\'t be reached. If you log out now, what you did since the last save stays behind.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay logged in')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Log out', style: TextStyle(color: ctx.palette.clay))),
        ],
      ),
    );
    if (force == true) {
      await sync.logOut(force: true);
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.palette.surface,
        title: const Text('Delete your account?'),
        content: Text(
            'This removes ${sync.email} and its saved progress from the server, for every device. Progress on this device stays here. It can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Delete account', style: TextStyle(color: ctx.palette.clay))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await sync.deleteAccount();
      messenger.showSnackBar(const SnackBar(content: Text('Account deleted')));
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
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
