import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart';
import '../vent_controller.dart';

class RecordingSheet extends ConsumerStatefulWidget {
  const RecordingSheet({super.key});

  @override
  ConsumerState<RecordingSheet> createState() => _RecordingSheetState();
}

class _RecordingSheetState extends ConsumerState<RecordingSheet> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ventControllerProvider);
    final controller = ref.read(ventControllerProvider.notifier);

    return Material(
      color: context.bgAlt,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radiusLg),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dragHandle(context),
              SizedBox(height: context.spaceLg),
              _buildHeader(context, state, controller),
              SizedBox(height: context.spaceXl),

              if (state.isRecording) ...[
                _buildRecordingView(context, state),
              ] else if (state.hasRecording) ...[
                _buildPlaybackView(context, state, controller),
              ],

              SizedBox(height: context.spaceXl),
              _buildActionButtons(context, state, controller),
              SizedBox(height: context.spaceMd),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────

  Widget _dragHandle(BuildContext context) {
    return Container(
      width: 44,
      height: 5,
      decoration: BoxDecoration(
        color: context.divider.withOpacity(0.8),
        borderRadius: BorderRadius.circular(context.radiusFull),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    VentState state,
    VentController controller,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(
            Icons.close,
            color: state.isRecording ? context.danger : context.textSecondary,
          ),
          onPressed: () => _handleClose(context, state, controller),
        ),
        Text(
          state.isRecording
              ? 'Recording…'
              : state.hasRecording
                  ? 'Your voice note'
                  : 'Voice note',
          style: context.titleMd,
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────

  Widget _buildRecordingView(BuildContext context, VentState state) {
    return Column(
      children: [
        Text(
          _formatDuration(state.recordingDuration),
          style: context.display.copyWith(
            color: context.danger,
            fontSize: 34,
          ),
        ),
        SizedBox(height: context.spaceLg),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: context.danger,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: context.spaceSm),
            Text(
              'Recording in progress...',
              style: context.bodySm.copyWith(color: context.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────

  Widget _buildPlaybackView(
    BuildContext context,
    VentState state,
    VentController controller,
  ) {
    final duration = state.audioDuration ?? Duration.zero;
    final position = state.playbackPosition;

    if (duration.inMilliseconds == 0) {
      return Column(
        children: [
          CircularProgressIndicator(color: context.primary),
          SizedBox(height: context.spaceMd),
          Text(
            'Loading audio...',
            style: context.bodySm.copyWith(color: context.textSecondary),
          ),
        ],
      );
    }

    final progress = position.inMilliseconds /
        duration.inMilliseconds.clamp(1, double.infinity);

    return Column(
      children: [
        GestureDetector(
          onTap: controller.togglePlayback,
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: context.gradient,
              shape: BoxShape.circle,
              boxShadow: [context.shadowGlow],
            ),
            child: Icon(
              state.isPlaying ? Icons.pause : Icons.play_arrow,
              color: context.textDark,
              size: 34,
            ),
          ),
        ),

        SizedBox(height: context.spaceLg),

        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: context.primary,
            inactiveTrackColor: context.divider.withOpacity(0.7),
            thumbColor: context.primary,
            overlayColor: context.primary.withOpacity(0.15),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (value) {
              final newPosition = Duration(
                milliseconds: (value * duration.inMilliseconds).round(),
              );
              controller.seekTo(newPosition);
            },
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(position), style: context.caption),
              Text(_formatDuration(duration), style: context.caption),
            ],
          ),
        ),

        SizedBox(height: context.spaceMd),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.spaceMd,
            vertical: context.spaceSm,
          ),
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(context.radiusFull),
            border: Border.all(
              color: context.divider.withOpacity(0.6),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info_outline, size: 16, color: context.textSecondary),
              SizedBox(width: context.spaceSm),
              Text(
                'Tap play to listen before releasing',
                style: context.caption.copyWith(color: context.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────

  Widget _buildActionButtons(
    BuildContext context,
    VentState state,
    VentController controller,
  ) {
    if (state.isRecording) {
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: controller.stopRecording,
          style: ElevatedButton.styleFrom(
            backgroundColor: context.surface,
            foregroundColor: context.text,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.radiusFull),
            ),
          ),
          child: Text(
            'Done recording',
            style: context.bodyLg.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    if (state.hasRecording) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: context.gradient,
                borderRadius: BorderRadius.circular(context.radiusFull),
                boxShadow: [context.shadowGlow],
              ),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.transparent,
                ),
                child: Text(
                  'Finish & let it go ✨',
                  style: context.bodyLg.copyWith(
                    color: context.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: context.spaceMd),
          TextButton.icon(
            onPressed: () async {
              await controller.cancelRecording();
              await controller.startRecording();
            },
            icon: Icon(Icons.refresh, color: context.textSecondary),
            label: Text(
              'Re-record',
              style: context.bodySm.copyWith(color: context.textSecondary),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  // ─────────────────────────────────────────────────────────────

  Future<void> _handleClose(
    BuildContext context,
    VentState state,
    VentController controller,
  ) async {
    if (!state.isRecording && !state.hasRecording) {
      Navigator.pop(context);
      return;
    }

    final discard = await _showDiscardDialog(context, state);
    if (discard == true && mounted) {
      await controller.cancelRecording();
      Navigator.pop(context);
    }
  }

  Future<bool?> _showDiscardDialog(BuildContext context, VentState state) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radiusLg),
        ),
        title: Text(
          state.isRecording ? 'Cancel recording?' : 'Discard voice note?',
          style: context.title,
        ),
        content: Text(
          'Your recording will be discarded.',
          style: context.bodySm.copyWith(color: context.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Keep', style: context.bodySm),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Discard',
              style: context.bodySm.copyWith(color: context.danger),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}
