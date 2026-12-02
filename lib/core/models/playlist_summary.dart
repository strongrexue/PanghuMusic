import 'enums.dart';

class PlaylistSummary {
  const PlaylistSummary({
    required this.id,
    required this.name,
    required this.source,
    this.coverUrl,
    this.creator,
    this.description,
    this.trackCount,
    this.playCount,
  });

  final String id;
  final String name;
  final MusicSource source;
  final String? coverUrl;
  final String? creator;
  final String? description;
  final int? trackCount;
  final int? playCount;

  String get key => '${source.code}:$id';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'source': source.code,
    if (coverUrl != null) 'coverUrl': coverUrl,
    if (creator != null) 'creator': creator,
    if (description != null) 'description': description,
    if (trackCount != null) 'trackCount': trackCount,
    if (playCount != null) 'playCount': playCount,
  };

  factory PlaylistSummary.fromJson(Map<String, dynamic> json) {
    final source = MusicSource.tryFromCode(json['source']?.toString() ?? '');
    return PlaylistSummary(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      source: source ?? MusicSource.wy,
      coverUrl: json['coverUrl']?.toString(),
      creator: json['creator']?.toString(),
      description: json['description']?.toString(),
      trackCount: (json['trackCount'] as num?)?.toInt(),
      playCount: (json['playCount'] as num?)?.toInt(),
    );
  }
}
