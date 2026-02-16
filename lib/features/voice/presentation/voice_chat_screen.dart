// lib/features/voice/presentation/voice_chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our theme extension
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
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        title: Text(
          "Syndrok Voice",
          style: context.titleMd,
        ),
        centerTitle: true,
        foregroundColor: context.text,
      ),
      body: Column(
        children: [
          // Particle Blob – the star of the show!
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
            padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Mute Button
                _buildControlButton(
                  icon: isMuted ? Icons.volume_off : Icons.volume_up,
                  onPressed: () => setState(() => isMuted = !isMuted),
                  backgroundColor: context.surface,
                ),

                SizedBox(width: context.spaceMd),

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
                  backgroundColor: context.primary,
                  size: 72,
                  iconSize: 36,
                  iconColor: Colors.white,
                  isRotating: isConnecting,
                ),

                SizedBox(width: context.spaceMd),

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
                  backgroundColor: context.surface,
                ),
              ],
            ),
          ),

          // Button Labels
          Padding(
            padding: EdgeInsets.only(top: context.spaceMd),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    isMuted ? "Unmute" : "Mute",
                    textAlign: TextAlign.center,
                    style: context.caption.copyWith(color: context.muted),
                  ),
                ),
                SizedBox(width: context.spaceMd),
                const SizedBox(width: 72), // Empty space under main button
                SizedBox(width: context.spaceMd),
                SizedBox(
                  width: 56,
                  child: Text(
                    "Cancel",
                    textAlign: TextAlign.center,
                    style: context.caption.copyWith(color: context.muted),
                  ),
                ),
              ],
            ),
          ),

          // Recording Status
          Padding(
            padding: EdgeInsets.symmetric(vertical: context.spaceLg),
            child: Text(
              isConnecting
                  ? "Connecting..."
                  : (recording ? "Listening..." : "Tap to speak"),
              style: context.bodySm.copyWith(color: context.muted),
            ),
          ),

          SizedBox(height: context.spaceXl),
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
      color: iconColor ?? context.text,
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
        borderRadius: BorderRadius.circular(context.radiusMd),
        boxShadow: [context.shadowMedium],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(context.radiusMd),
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

    vs.onAiText = (txt) => setState(() => displayedText += txt);
    vs.onUserTranscript = (txt) => setState(() => displayedText += "\nYou: $txt\n");
    vs.onAiSpeaking = (speaking) => setState(() => aiSpeaking = speaking);

    await vs.start(key);
  }

  Future<void> stopSession() async {
    final vs = ref.read(voiceSessionProvider);
    await vs.stop();
    setState(() => aiSpeaking = false);
  }
}