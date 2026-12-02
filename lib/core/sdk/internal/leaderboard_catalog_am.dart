import '../../models/enums.dart';
import '../../models/leaderboard_info.dart';

/// Apple Music Hot Songs, one board per storefront, from the public
/// Apple Music RSS feed (rss.marketingtools.apple.com) — the same source
/// LX's 榜单速递 uses. No developer token or card needed; the boardId is
/// the storefront country code.
const amLeaderboards = <LeaderboardSummary>[
  LeaderboardSummary(
    id: 'am__cn',
    boardId: 'cn',
    name: '中国热歌榜',
    source: MusicSource.am,
  ),
  LeaderboardSummary(
    id: 'am__us',
    boardId: 'us',
    name: '美国热歌榜',
    source: MusicSource.am,
  ),
  LeaderboardSummary(
    id: 'am__kr',
    boardId: 'kr',
    name: '韩国热歌榜',
    source: MusicSource.am,
  ),
  LeaderboardSummary(
    id: 'am__jp',
    boardId: 'jp',
    name: '日本热歌榜',
    source: MusicSource.am,
  ),
];
