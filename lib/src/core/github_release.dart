import 'dart:convert';

/// Minimal view of a GitHub release (`/repos/{owner}/{repo}/releases/latest`).
class YomiRelease {
  final String tag;
  final String name;
  final String body;
  final String htmlUrl;
  final List<YomiReleaseAsset> assets;

  const YomiRelease({
    required this.tag,
    required this.name,
    required this.body,
    required this.htmlUrl,
    required this.assets,
  });

  String get version => tag.replaceFirst(RegExp(r'^[vV]'), '');

  factory YomiRelease.fromJson(Map<String, dynamic> j) => YomiRelease(
    tag: j['tag_name'] as String? ?? '',
    name: j['name'] as String? ?? '',
    body: j['body'] as String? ?? '',
    htmlUrl: j['html_url'] as String? ?? '',
    assets: [
      for (final a in (j['assets'] as List? ?? const []))
        YomiReleaseAsset.fromJson((a as Map).cast<String, dynamic>()),
    ],
  );

  static YomiRelease parse(String body) =>
      YomiRelease.fromJson((jsonDecode(body) as Map).cast<String, dynamic>());
}

class YomiReleaseAsset {
  final String name;
  final String url;
  final int size;
  final String? sha256;

  const YomiReleaseAsset({
    required this.name,
    required this.url,
    required this.size,
    this.sha256,
  });

  factory YomiReleaseAsset.fromJson(Map<String, dynamic> j) {
    final digest = j['digest'] as String?;
    return YomiReleaseAsset(
      name: j['name'] as String? ?? '',
      url: j['browser_download_url'] as String? ?? '',
      size: (j['size'] as num?)?.toInt() ?? 0,
      sha256: digest != null && digest.startsWith('sha256:')
          ? digest.substring(7)
          : null,
    );
  }
}
