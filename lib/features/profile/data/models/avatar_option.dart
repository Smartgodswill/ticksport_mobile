class AvatarOption {
  final String id;
  final String url;

  const AvatarOption({required this.id, required this.url});

  factory AvatarOption.fromJson(Map<String, dynamic> j) => AvatarOption(
        id: j['id'] as String,
        url: j['url'] as String,
      );
}
