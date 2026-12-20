class BridgeTask {
  final String id;
  final String prompt;
  final String cwd;
  final String preset;
  final String status;
  final String summary;

  const BridgeTask({
    required this.id,
    required this.prompt,
    required this.cwd,
    required this.preset,
    this.status = 'queued',
    this.summary = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'cwd': cwd,
        'preset': preset,
      };
}
