import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/OpenUp/presentation/widgets/recording_sheet.dart';
import 'vent_controller.dart';
import 'widgets/let_go_animation.dart';

class VentScreen extends ConsumerStatefulWidget {
  const VentScreen({super.key});

  @override
  ConsumerState<VentScreen> createState() => _VentScreenState();
}

class _VentScreenState extends ConsumerState<VentScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ventControllerProvider);
    final controller = ref.read(ventControllerProvider.notifier);

    return Scaffold(
      backgroundColor: context.bgAlt,
      body: SafeArea(
        child: state.released
            ? LetGoAnimation(
                text: state.text,
                onFinished: () {
                  if (mounted) Navigator.pop(context);
                },
              )
            : Column(
                children: [
                  _buildAppBar(context),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: context.spaceXl),
                          _buildTitleSection(context),
                          SizedBox(height: context.spaceXl + context.spaceMd),
                          _buildTextInputContainer(context, controller, state),
                          SizedBox(height: context.spaceLg + context.spaceMd),
                          _buildDivider(context),
                          SizedBox(height: context.spaceLg),
                          _buildVoiceButton(context, state, controller),
                          SizedBox(height: context.spaceXl),
                          _buildLetItGoButton(context, state, controller),
                          SizedBox(height: context.spaceMd),
                          _buildBottomText(context),
                          SizedBox(height: context.spaceXl),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceMd,
        vertical: context.spaceMd,
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: context.textSecondary,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              'OPEN UP',
              textAlign: TextAlign.center,
              style: context.captionStrong.copyWith(
                letterSpacing: 1.8,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildTitleSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Release your\nthoughts',
          textAlign: TextAlign.center,
          style: context.display.copyWith(
            fontSize: 36, // still allowed but consistent
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        SizedBox(height: context.spaceLg),
        Text(
          'Everything you share here is temporary.\nIt stays with you, then disappears forever.',
          textAlign: TextAlign.center,
          style: context.body.copyWith(
            color: context.muted,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildTextInputContainer(
    BuildContext context,
    VentController controller,
    VentState state,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(context.radiusLg),
          border: Border.all(
            color: context.divider.withOpacity(0.6),
            width: 1,
          ),
          boxShadow: [context.shadowLow],
        ),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                maxLines: null,
                expands: true,
                style: context.body.copyWith(
                  height: 1.6,
                ),
                decoration: InputDecoration(
                  hintText: "What's weighing on you? Let the words flow out...",
                  hintStyle: context.body.copyWith(
                    color: context.hint,
                    height: 1.6,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(context.spaceLg),
                ),
                onChanged: controller.updateText,
                enabled: !state.hasRecording,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.spaceLg,
                vertical: context.spaceMd,
              ),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: context.divider.withOpacity(0.5),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: context.muted,
                  ),
                  SizedBox(width: context.spaceSm),
                  Text(
                    'ENCRYPTED & PRIVATE',
                    style: context.captionStrong.copyWith(
                      color: context.muted,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: context.divider.withOpacity(0.7),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
            child: Text(
              'OR',
              style: context.captionStrong.copyWith(
                color: context.muted,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              color: context.divider.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceButton(
    BuildContext context,
    VentState state,
    VentController controller,
  ) {
    if (state.hasRecording) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: EdgeInsets.all(context.spaceMd),
          decoration: BoxDecoration(
            color: context.surface,
            borderRadius: BorderRadius.circular(context.radiusLg),
            border: Border.all(color: context.primary.withOpacity(0.3)),
            boxShadow: [context.shadowLow],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mic,
                  color: context.primary,
                  size: 20,
                ),
              ),
              SizedBox(width: context.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Voice note recorded',
                      style: context.bodySm.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: context.spaceXs),
                    Text(
                      _formatDuration(state.audioDuration ?? Duration.zero),
                      style: context.caption.copyWith(
                        color: context.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: context.textSecondary,
                  size: 20,
                ),
                onPressed: controller.cancelRecording,
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () async {
        final started = await controller.startRecording();

        if (!started) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Failed to start recording. Please check microphone permissions.',
                ),
                backgroundColor: context.danger,
              ),
            );
          }
          return;
        }

        if (!mounted) return;

        await showModalBottomSheet(
          context: context,
          isDismissible: false,
          enableDrag: false,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const RecordingSheet(),
        );
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: context.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.divider.withOpacity(0.6),
                  width: 1.5,
                ),
                boxShadow: [context.shadowLow],
              ),
              child: Center(
                child: Icon(
                  Icons.mic_none_outlined,
                  color: context.primary,
                  size: 32,
                ),
              ),
            ),
            SizedBox(height: context.spaceMd),
            Text(
              'Tap to record',
              style: context.bodySm.copyWith(
                color: context.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLetItGoButton(
    BuildContext context,
    VentState state,
    VentController controller,
  ) {
    final hasContent = state.hasContent;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: hasContent ? context.primary : context.inactive,
          borderRadius: BorderRadius.circular(context.radiusFull),
          boxShadow: hasContent ? [context.shadowMedium] : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: hasContent ? controller.letItGo : null,
            borderRadius: BorderRadius.circular(context.radiusFull),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Let it go',
                    style: context.bodyLg.copyWith(
                      fontWeight: FontWeight.w600,
                      color: hasContent ? Colors.white : context.muted,
                    ),
                  ),
                  SizedBox(width: context.spaceSm),
                  Text(
                    '✨',
                    style: TextStyle(
                      fontSize: 18,
                      color: hasContent ? Colors.white : context.muted,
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

  Widget _buildBottomText(BuildContext context) {
    return Center(
      child: Text(
        'PRESS TO DISSOLVE AND DELETE FOREVER',
        style: context.captionStrong.copyWith(
          color: context.muted.withOpacity(0.6),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
