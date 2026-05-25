sealed class Message {}

class SurfaceAddedMessage extends Message {
  final String surfaceId;

  SurfaceAddedMessage({required this.surfaceId});
}

class UserMessage extends Message {
  final String text;

  UserMessage({required this.text});
}

class ModelMessage extends Message {
  final String text;

  ModelMessage({required this.text});
}
