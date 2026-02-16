import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'breath_controller.dart';

final breathControllerProvider =
    NotifierProvider<BreathController, BreathState>(
  BreathController.new,
);
