import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

class ArinahInvitationMusic extends ChangeNotifier {
  ArinahInvitationMusic() : _audio = _createAudio();

  static const _asset = String.fromEnvironment(
    'ARINAH_HAFIY_MUSIC_ASSET',
    defaultValue: 'assets/themes/arinah_hafiy/matcha/wedding-song.m4a',
  );
  static const _volume = .24;

  final web.HTMLAudioElement? _audio;
  web.AudioContext? _context;
  web.GainNode? _gain;
  bool _revealed = false;
  bool _starting = false;
  bool _playing = false;
  bool _muted = false;
  bool _disposed = false;

  bool get available => _audio != null;
  bool get muted => _muted || (!_playing && !_starting);

  static web.HTMLAudioElement? _createAudio() {
    if (_asset.isEmpty) return null;
    return web.HTMLAudioElement()
      ..loop = true
      ..preload = 'auto'
      ..src = Uri.parse(
        web.document.baseURI,
      ).resolve('assets/$_asset').toString();
  }

  void warmUp() {
    final audio = _audio;
    if (audio == null || _disposed || _gain != null) return;
    try {
      _prepareGraph(audio);
    } catch (_) {
      // Browsers that require a gesture can retry when the guest taps.
    }
  }

  web.AudioContext _prepareGraph(web.HTMLAudioElement audio) {
    final context = _context ??= web.AudioContext();
    if (_gain == null) {
      final gain = context.createGain();
      gain.gain.value = 0;
      context.createMediaElementSource(audio).connect(gain);
      gain.connect(context.destination);
      _gain = gain;
    }
    return context;
  }

  // Invoke from the opening tap while the browser grants audio activation.
  void prepare() => unawaited(_startFromGesture());

  void reveal() {
    if (!available || _revealed) return;
    _revealed = true;
    if (_playing) _beginMusic();
  }

  void toggleMute() {
    if (!available || !_revealed) return;
    if (!_playing && !_starting) {
      _muted = false;
      prepare();
      return;
    }
    _muted = !_muted;
    if (_playing) {
      final context = _context!;
      if (!_muted && context.state != 'running') {
        unawaited(_resume(context));
      }
      _setVolume(_muted ? 0 : _volume, .18);
    }
    notifyListeners();
  }

  Future<void> _startFromGesture() async {
    final audio = _audio;
    if (audio == null || _starting || _playing || _disposed) return;
    _starting = true;
    try {
      final context = _prepareGraph(audio);

      // Start the loop through a silent gain node, then reveal it with the card.
      final resume = context.resume().toDart;
      final play = audio.play().toDart;
      await Future.wait([resume, play], eagerError: true);
      if (_disposed) return;
      _playing = true;
      if (_revealed) _beginMusic();
    } catch (_) {
      // A blocked or failed start can be retried using the sound control.
      if (!_disposed) audio.pause();
    } finally {
      _starting = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _resume(web.AudioContext context) async {
    try {
      await context.resume().toDart;
    } catch (_) {
      if (_disposed) return;
      _muted = true;
      _setVolume(0, 0);
      notifyListeners();
    }
  }

  void _beginMusic() {
    _audio!.currentTime = 0;
    if (!_muted) _setVolume(_volume, 1.2);
  }

  void _setVolume(double volume, double duration) {
    final gain = _gain!.gain;
    final now = _context!.currentTime;
    final current = gain.value;
    gain.cancelScheduledValues(now);
    gain.setValueAtTime(current, now);
    gain.linearRampToValueAtTime(volume, now + duration);
  }

  @override
  void dispose() {
    _disposed = true;
    _audio?.pause();
    _audio?.removeAttribute('src');
    _audio?.load();
    final context = _context;
    if (context != null) unawaited(_close(context));
    super.dispose();
  }

  Future<void> _close(web.AudioContext context) async {
    try {
      await context.close().toDart;
    } catch (_) {
      // Playback has already stopped.
    }
  }
}
