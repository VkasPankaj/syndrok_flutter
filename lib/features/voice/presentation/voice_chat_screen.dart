// voice_check_in_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/features/voice/presentation/widgets/ParticleBlobPainter.dart';
import '../voice_providers.dart';

class VoiceChatScreen extends ConsumerStatefulWidget {
  const VoiceChatScreen({super.key});

  @override
  ConsumerState createState() => _VoiceChatScreenState();
}

class _VoiceChatScreenState extends ConsumerState<VoiceChatScreen>
    with SingleTickerProviderStateMixin {
  String displayedText = "";
  bool recording = false;
  bool isConnecting = false;
  bool isMuted = false;
  bool aiSpeaking = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Voice Chat",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Particle Blob
          Expanded(
            child: Center(
              child: SizedBox(
                width: 300,
                height: 300,
                child: Interactive3DSphereBlob(
                  isSpeaking: aiSpeaking,
                  isRecording: recording,
                ),
              ),
            ),
          ),

          // Control Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Mute Button (Speaker Icon)
                _buildControlButton(
                  icon: isMuted ? Icons.volume_off : Icons.volume_up,
                  onPressed: () async {
                    setState(() => isMuted = !isMuted);
                    // final vs = ref.read(voiceSessionProvider);
                    // Mute/unmute the local stream
                    // if (vs._localStream != null) {
                    //   for (var track in vs._localStream!.getAudioTracks()) {
                    //     track.enabled = !isMuted;
                    //   }
                    // }
                  },
                  backgroundColor: const Color(0xFF2A2A2A),
                ),

                const SizedBox(width: 16),

                // Main Mic Button
                _buildControlButton(
                  icon: isConnecting 
                      ? Icons.sync 
                      : (recording ? Icons.mic : Icons.mic_none),
                  onPressed: () async {
                    if (!recording && !isConnecting) {
                      setState(() => isConnecting = true);
                      await startSession();
                      setState(() {
                        isConnecting = false;
                        recording = true;
                      });
                    } else if (recording) {
                      await stopSession();
                      setState(() => recording = false);
                    }
                  },
                  backgroundColor: const Color(0xFF2D9B9B),
                  size: 72,
                  iconSize: 36,
                  iconColor: Colors.white,
                  isRotating: isConnecting,
                ),

                const SizedBox(width: 16),

                // Cancel Button
                _buildControlButton(
                  icon: Icons.close,
                  onPressed: () {
                    if (recording) {
                      stopSession();
                      setState(() => recording = false);
                    }
                    Navigator.pop(context);
                  },
                  backgroundColor: const Color(0xFF2A2A2A),
                ),
              ],
            ),
          ),

          // Button Labels
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    isMuted ? "Unmute" : "Mute",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                const SizedBox(
                  width: 72,
                  child: Text(
                    "",
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 16),
                const SizedBox(
                  width: 56,
                  child: Text(
                    "Cancel",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Recording Status
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              isConnecting
                  ? "Connecting..."
                  : (recording
                      ? "Tap to start or stop "
                      : "Tap to start or stop "),
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 14,
              ),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color backgroundColor,
    double size = 56,
    double iconSize = 24,
    Color? iconColor,
    bool isRotating = false,
  }) {
    Widget iconWidget = Icon(
      icon,
      size: iconSize,
      color: iconColor ?? Colors.white,
    );

    if (isRotating) {
      iconWidget = RotationTransition(
        turns: const AlwaysStoppedAnimation(0.5),
        child: iconWidget,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(child: iconWidget),
        ),
      ),
    );
  }

  Future<void> startSession() async {
    final repo = ref.read(voiceRepositoryProvider);
    final session = await repo.createSession();

    final key = session["ephemeralKey"];
    final vs = ref.read(voiceSessionProvider);

    vs.onAiText = (txt) {
      setState(() => displayedText += txt);
    };

    vs.onUserTranscript = (txt) {
      setState(() => displayedText += "\nYou: $txt\n");
    };

    vs.onAiSpeaking = (speaking) {
      setState(() => aiSpeaking = speaking);
    };

    await vs.start(key);
  }

  Future<void> stopSession() async {
    final vs = ref.read(voiceSessionProvider);
    await vs.stop();
    setState(() => aiSpeaking = false);
  }
}