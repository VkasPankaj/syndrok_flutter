import 'dart:async';
import 'package:eventsource/eventsource.dart';

class ChatStreamService {
  EventSource? _source;

  Stream<String> listen({required String url}) async* {
    _source = await EventSource.connect(url);

    // Skip any null SSE events to avoid type errors
    yield* _source!
        .where((event) => event.data != null)
        .map((event) => event.data!);
  }

  void close() {
    _source?.client.close();
  }
}
