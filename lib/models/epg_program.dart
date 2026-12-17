import '../gm/gm_epg_extra.dart';

/// A single XMLTV `<programme>` entry: one show airing on one channel
/// between [start] and [stop].
class EpgProgram {
  EpgProgram({
    required this.channelId,
    required this.title,
    required this.start,
    required this.stop,
    this.description,
    this.extra,
    this.live = false,
  });

  final String channelId;
  final String title;
  final String? description;

  /// Vesper GM: picture, categories, season / episode and sub-title from
  /// the guide (lib/gm/gm_epg_extra.dart); null when the guide has none.
  final EpgExtra? extra;

  /// Vesper GM: the guide's title began with "Live:" (taken off [title]).
  final bool live;
  final DateTime start;
  final DateTime stop;

  bool isNowPlaying(DateTime now) => !now.isBefore(start) && now.isBefore(stop);
}
