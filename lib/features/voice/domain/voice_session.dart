import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class VoiceSession {
  RTCPeerConnection? _pc;
  RTCDataChannel? _dc;
  MediaStream? _localStream;
  MediaStream? _remoteStream;
  RTCVideoRenderer? _remoteRenderer;

  // AI Talking Detection
  bool _aiSpeaking = false;
  Timer? _aiSpeakingDebounce;
  DateTime? _lastAiSpeechEnd;

  // Event Queue (Fix: DC not open yet)
  final List<Map<String, dynamic>> _eventQueue = [];
  bool _sessionConfigured = false;

  // Callbacks
  Function(String text)? onAiText;
  Function(String text)? onUserTranscript;
  Function(bool speaking)? onAiSpeaking;

  // --------------------------------------------
  // START SESSION
  // --------------------------------------------
  Future<void> start(String apiKey) async {
    debugPrint("Starting OpenAI Realtime Voice Session...");

    await _initMic();
    await _initPeerConnection();
    await _createOfferAndConnect(apiKey);

    debugPrint("Voice Session Ready & Connected to OpenAI Realtime.");
  }

  // --------------------------------------------
  // 1. Init Microphone
  // --------------------------------------------
  Future<void> _initMic() async {
    debugPrint("Requesting microphone...");

    _localStream = await navigator.mediaDevices.getUserMedia({
      "audio": {
        "echoCancellation": true,
        "noiseSuppression": true,
        "autoGainControl": true,
        "googEchoCancellation": true,
        "googNoiseSuppression": true,
        "googAutoGainControl": true,
        "googHighpassFilter": true,
        "channelCount": 1,
        "sampleRate": 24000,
      },
      "video": false,
    });

    debugPrint("Microphone ready: ${_localStream?.id}");
  }

  // --------------------------------------------
  // 2. PeerConnection + DataChannel
  // --------------------------------------------
  Future<void> _initPeerConnection() async {
    final config = {
      "iceServers": [
        {"urls": "stun:stun.l.google.com:19302"},
        {"urls": "stun:stun1.l.google.com:19302"},
      ],
      "sdpSemantics": "unified-plan",
    };

    _pc = await createPeerConnection(config);

    // Remote renderer for AI audio
    _remoteRenderer = RTCVideoRenderer();
    await _remoteRenderer!.initialize();

    // Route audio to earpiece (best echo control)
    Future.delayed(const Duration(milliseconds: 400), () async {
      try {
        await Helper.setSpeakerphoneOn(false);
        debugPrint("Audio routed to earpiece.");
      } catch (e) {
        debugPrint("Could not route audio: $e");
      }
    });

    _pc!.onConnectionState = (s) {
      debugPrint("PeerConnection state: $s");
    };

    _pc!.onIceConnectionState = (s) {
      debugPrint("ICE state: $s");
    };

    _pc!.onTrack = (RTCTrackEvent ev) {
      if (ev.track.kind == "audio" && ev.streams.isNotEmpty) {
        debugPrint("Remote audio track received.");
        _remoteStream = ev.streams[0];
        _remoteRenderer?.srcObject = _remoteStream;
      }
    };

    // Add mic track
    for (var t in _localStream!.getTracks()) {
      _pc!.addTrack(t, _localStream!);
    }

    // Create DataChannel
    final dcInit = RTCDataChannelInit()
      ..ordered = true
      ..maxRetransmits = 30;

    _dc = await _pc!.createDataChannel("oai-events", dcInit);

    _dc!.onDataChannelState = (state) {
      debugPrint("DataChannel state: $state");

      if (state == RTCDataChannelState.RTCDataChannelOpen) {
        // Flush queued events
        for (final ev in _eventQueue) {
          _dc!.send(RTCDataChannelMessage(jsonEncode(ev)));
        }
        _eventQueue.clear();

        // Configure server-side VAD once
        if (!_sessionConfigured) {
          _configureSession();
        }
      }
    };

    _dc!.onMessage = (msg) {
      if (msg.isBinary) return;
      try {
        final map = jsonDecode(msg.text);
        _handleEvent(map);
      } catch (e) {
        debugPrint("Error parsing event: $e");
      }
    };
  }

  // --------------------------------------------
  // 3. Create Offer + Send to OpenAI
  // --------------------------------------------
  Future<void> _createOfferAndConnect(String apiKey) async {
    final offer = await _pc!.createOffer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': false,
    });
    await _pc!.setLocalDescription(offer);

    final answerSDP = await _sendOfferToOpenAI(apiKey, offer.sdp!);

    await _pc!.setRemoteDescription(
      RTCSessionDescription(answerSDP, "answer"),
    );

    debugPrint("Remote SDP answer applied.");
  }

  Future<String> _sendOfferToOpenAI(String apiKey, String sdp) async {
    final url =
        "https://api.openai.com/v1/realtime?model=gpt-4o-realtime-preview-2024-12-17";

    final res = await WebRTCUtils.httpPost(
      url: url,
      headers: {
        "Authorization": "Bearer $apiKey", // DO NOT print this
        "Content-Type": "application/sdp",
        "OpenAI-Beta": "realtime=v1",
      },
      body: sdp,
    );

    if (res.status != 200 && res.status != 201) {
      throw Exception("OpenAI Realtime connect failed: ${res.status}");
    }

    return res.body;
  }

  // --------------------------------------------
  // Server-side VAD + Whisper
  // --------------------------------------------
  void _configureSession() {
    _sessionConfigured = true;

    _sendEvent({
      "type": "session.update",
      "session": {
        "turn_detection": {
          "type": "server_vad",
          "threshold": 0.5,
          "prefix_padding_ms": 300,
          "silence_duration_ms": 600,
        },
        "input_audio_transcription": {
          "model": "whisper-1",
        }
      }
    });

    debugPrint("Session configured with server VAD.");
  }

  // --------------------------------------------
  // 4. Handle Incoming Events
  // --------------------------------------------
  void _handleEvent(Map<String, dynamic> event) {
    final type = event["type"];

    switch (type) {
      // --- AI AUDIO ---
      case "response.audio.delta":
        if (!_aiSpeaking) {
          _aiSpeaking = true;
          onAiSpeaking?.call(true);
          debugPrint("AI started speaking.");
        }
        _aiSpeakingDebounce?.cancel();
        break;

      case "response.audio.done":
        _aiSpeakingDebounce?.cancel();
        _aiSpeakingDebounce = Timer(const Duration(milliseconds: 800), () {
          if (_aiSpeaking) {
            _aiSpeaking = false;
            _lastAiSpeechEnd = DateTime.now();
            onAiSpeaking?.call(false);
            debugPrint("AI stopped speaking.");
          }
        });
        break;

      // --- AI TEXT ---
      case "response.text.delta":
      case "response.output_text.delta":
        final delta = event["delta"]?.toString();
        if (delta != null && delta.isNotEmpty) onAiText?.call(delta);
        break;

      case "response.text.done":
      case "response.output_text.done":
        final text =
            event["text"]?.toString() ?? event["output"]?.toString() ?? "";
        if (text.isNotEmpty) onAiText?.call(text);
        break;

      case "response.done":
        _aiSpeakingDebounce?.cancel();
        _aiSpeaking = false;
        _lastAiSpeechEnd = DateTime.now();
        onAiSpeaking?.call(false);
        break;

      // --- USER SPEECH ---
      case "conversation.item.input_audio_transcription.delta":
        final delta = event["delta"]?.toString().trim();
        if (_shouldAcceptUserSpeech()) {
          if (delta != null && delta.isNotEmpty) {
            onUserTranscript?.call(delta);
          }
        }
        break;

      case "conversation.item.input_audio_transcription.completed":
        final t = event["transcript"]?.toString().trim();
        if (t != null && t.isNotEmpty && _shouldAcceptUserSpeech()) {
          onUserTranscript?.call(t);
        }
        break;

      // --- SYSTEM EVENTS ---
      case "session.created":
      case "session.updated":
        debugPrint("Session event: $type");
        break;

      case "error":
        debugPrint("Realtime ERROR: ${event["error"]}");
        break;
    }
  }

  bool _shouldAcceptUserSpeech() {
    if (_aiSpeaking) return false;
    if (_lastAiSpeechEnd == null) return true;
    return DateTime.now().difference(_lastAiSpeechEnd!).inMilliseconds > 800;
  }

  // --------------------------------------------
  // Send Event (with queue)
  // --------------------------------------------
  void _sendEvent(Map<String, dynamic> event) {
    if (_dc?.state != RTCDataChannelState.RTCDataChannelOpen) {
      debugPrint("Queueing event until DC opens: ${event["type"]}");
      _eventQueue.add(event);
      return;
    }

    try {
      _dc!.send(RTCDataChannelMessage(jsonEncode(event)));
      debugPrint("Sent event: ${event["type"]}");
    } catch (e) {
      debugPrint("Send failed, queued: ${event["type"]}");
      _eventQueue.add(event);
    }
  }

  // Manual user text injection
  void sendText(String text) {
    _sendEvent({
      "type": "conversation.item.create",
      "item": {
        "type": "message",
        "role": "user",
        "content": [
          {"type": "input_text", "text": text},
        ]
      }
    });

    _sendEvent({"type": "response.create"});
  }

  // --------------------------------------------
  // STOP & CLEANUP
  // --------------------------------------------
  Future<void> stop() async {
    debugPrint("Stopping session...");

    try {
      _aiSpeakingDebounce?.cancel();
    } catch (_) {}

    try {
      await _dc?.close();
    } catch (_) {}

    try {
      await _pc?.close();
    } catch (_) {}

    try {
      for (var t in _localStream?.getTracks() ?? []) {
        t.stop();
      }
      await _localStream?.dispose();
    } catch (_) {}

    try {
      await _remoteRenderer?.dispose();
    } catch (_) {}

    try {
      await _remoteStream?.dispose();
    } catch (_) {}

    _pc = null;
    _dc = null;
    _localStream = null;
    _remoteStream = null;
    _remoteRenderer = null;

    _eventQueue.clear();
    _sessionConfigured = false;

    debugPrint("Voice session fully stopped.");
  }
}

// ---------------------------------------------------------
// HTTP Helper
// ---------------------------------------------------------
class WebRTCResponse {
  final int status;
  final String body;
  WebRTCResponse({required this.status, required this.body});
}

class WebRTCUtils {
  static Future<WebRTCResponse> httpPost({
    required String url,
    required Map<String, String> headers,
    required String body,
  }) async {
    final client = HttpClient();
    try {
      final uri = Uri.parse(url);
      final req = await client.postUrl(uri);

      headers.forEach(req.headers.set);
      req.add(utf8.encode(body));

      final res = await req.close();
      final text = await res.transform(utf8.decoder).join();

      return WebRTCResponse(status: res.statusCode, body: text);
    } finally {
      client.close();
    }
  }
}
