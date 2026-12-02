// 花火 50 预设成套数据表。
//
// 蓝本 `src/components/visualizer/hanabi/catalog.ts` 的逐字移植（数值照抄，
// 结构照搬 `family()` 的 base + recipe 合并语义）：10 族 × 5 = 50 种成套
// 预设，每种含 layout + block + enter + sing + exit + palette + text
// （heroSize/emphasis/tilt/stagger/outline/hardShadow）+ region + burst +
// burstAt + sungBurst + launch + camera + ornaments。
//
// 用法：`hanabiProfileOf(shot.preset)` 取一镜的完整预设；`kHanabiProfiles`
// 是全部 50 种（顺序与蓝本 `HANABI_PROFILES` 一致）；未知 kind 退回第一种
// （蓝本 `profileOf` 的 fallback：打上·菊）。
//
// 注意：
// - burst kind 用蓝本字符串（如 'willow-ring'）；`_particlePreset` 负责映
//   射到 `HanabiBurstPreset`（大小写不敏感）。
// - ornament kind 用蓝本字符串（如 'dash-circle'）；`planHanabiOrnaments`
//   负责归一化到内部 kind 名。
// - `burst`/`sungBurst` 的 count/radius/duration/trail/twinkle 为 null 时
//   取 `hanabiBurstCatalog` 的基准值；`small()`（被唱到的字的小烟花）
//   默认 count 14 / radius 0.05 / duration 0.8（蓝本 `small()`）。

/// 一条装饰件规约（蓝本 `OrnamentSpec`）。
class HanabiOrnamentSpecData {
  const HanabiOrnamentSpecData({
    required this.kind,
    required this.placement,
    required this.layer,
    this.density = 0.6,
    this.scale = 1,
    this.color = 'accent',
    this.delay = 0,
  });

  /// 蓝本 kind 名（如 'rays'、'dash-circle'）。
  final String kind;

  /// 'glyphs' | 'around' | 'behind' | 'corners' | 'line-start' |
  /// 'line-end' | 'screen'。
  final String placement;

  /// 'back' | 'front'。
  final String layer;

  final double density;
  final double scale;

  /// 'spark' | 'block' | 'paper' | 'glow' | 'accent'。
  final String color;

  final double delay;
}

/// 一组烟花规约（蓝本 `BurstSpec`）。count/radius/duration/trail/twinkle
/// 为 null 时取基准预设值。
class HanabiBurstData {
  const HanabiBurstData({
    required this.kind,
    required this.colors,
    this.count,
    this.radius,
    this.duration,
    this.trail,
    this.twinkle,
  });

  /// 蓝本 kind 名（如 'kiku'、'willow-ring'）。
  final String kind;

  /// 调色板 sparks 的下标。
  final List<int> colors;

  final int? count;
  final double? radius;
  final double? duration;
  final double? trail;
  final double? twinkle;
}

/// 文字区（蓝本 `Region`）：0..1 分数，cx/cy 为区域中心。
class HanabiRegionData {
  const HanabiRegionData(this.cx, this.cy, this.w, this.h);

  final double cx;
  final double cy;
  final double w;
  final double h;
}

/// 一条成套预设（蓝本 `HanabiProfile`，已合并族 base）。
class HanabiProfileData {
  const HanabiProfileData({
    required this.kind,
    required this.label,
    required this.family,
    required this.mood,
    required this.layout,
    required this.block,
    required this.enter,
    required this.sing,
    required this.exit,
    required this.palette,
    required this.heroSize,
    required this.emphasis,
    required this.tilt,
    required this.stagger,
    required this.outline,
    required this.hardShadow,
    required this.region,
    required this.burst,
    required this.burstAt,
    required this.sungBurst,
    required this.launch,
    required this.cameraRise,
    required this.cameraPush,
    required this.cameraRoll,
    required this.cameraPunch,
    required this.ornaments,
  });

  final String kind;
  final String label;
  final String family;

  /// 'loud' | 'neutral' | 'quiet'。
  final String mood;

  /// 'center' | 'left' | 'right' | 'stagger' | 'diagonal' | 'scatter' |
  /// 'vertical' | 'vertical-split' | 'arc'。
  final String layout;

  final String block;
  final String enter;
  final String sing;
  final String exit;

  /// 'night' | 'festival' | 'pastel' | 'mono' | 'gold' | 'neon' |
  /// 'sakura' | 'kawaii' | 'ocean'。
  final String palette;

  final double heroSize;
  final double emphasis;
  final double tilt;
  final double stagger;
  final bool outline;
  final bool hardShadow;
  final HanabiRegionData region;

  /// 主烟花；null = 不开。
  final HanabiBurstData? burst;

  /// 'behind' | 'above' | 'sides' | 'sky'。
  final String burstAt;

  /// 被唱到的字的小烟花；null = 不开。
  final HanabiBurstData? sungBurst;

  final bool launch;
  final double cameraRise;
  final double cameraPush;
  final double cameraRoll;
  final double cameraPunch;
  final List<HanabiOrnamentSpecData> ornaments;
}

/// 文字区表（蓝本 `REGIONS`）。
const Map<String, HanabiRegionData> kHanabiRegions =
    <String, HanabiRegionData>{
  'center': HanabiRegionData(0.5, 0.5, 0.74, 0.34),
  'centerHigh': HanabiRegionData(0.5, 0.45, 0.72, 0.32),
  'left': HanabiRegionData(0.42, 0.56, 0.6, 0.34),
  'right': HanabiRegionData(0.58, 0.46, 0.6, 0.34),
  'stagger': HanabiRegionData(0.5, 0.5, 0.7, 0.46),
  'diagonal': HanabiRegionData(0.5, 0.5, 0.74, 0.5),
  'scatter': HanabiRegionData(0.5, 0.5, 0.78, 0.56),
  'vertical': HanabiRegionData(0.5, 0.5, 0.34, 0.72),
  'verticalRight': HanabiRegionData(0.62, 0.5, 0.3, 0.72),
  'verticalSplit': HanabiRegionData(0.5, 0.5, 0.46, 0.72),
  'arc': HanabiRegionData(0.5, 0.54, 0.74, 0.4),
  'giant': HanabiRegionData(0.5, 0.5, 0.8, 0.52),
  'giantLeft': HanabiRegionData(0.44, 0.52, 0.68, 0.5),
};

/// layout → 默认文字区（蓝本 `REGION_OF_LAYOUT`）。
const Map<String, HanabiRegionData> kHanabiRegionOfLayout =
    <String, HanabiRegionData>{
  'center': HanabiRegionData(0.5, 0.5, 0.74, 0.34),
  'left': HanabiRegionData(0.42, 0.56, 0.6, 0.34),
  'right': HanabiRegionData(0.58, 0.46, 0.6, 0.34),
  'stagger': HanabiRegionData(0.5, 0.5, 0.7, 0.46),
  'diagonal': HanabiRegionData(0.5, 0.5, 0.74, 0.5),
  'scatter': HanabiRegionData(0.5, 0.5, 0.78, 0.56),
  'vertical': HanabiRegionData(0.5, 0.5, 0.34, 0.72),
  'vertical-split': HanabiRegionData(0.5, 0.5, 0.46, 0.72),
  'arc': HanabiRegionData(0.5, 0.54, 0.74, 0.4),
};

/// 50 种成套预设（顺序与蓝本 `HANABI_PROFILES` 一致）。
const List<HanabiProfileData> kHanabiProfiles = <HanabiProfileData>[
  // ── 打上 uchiage：heroSize 0.1 / emphasis 0.45 / stagger 0.045 /
  // hardShadow, burstAt above, launch, camera rise 0.72 / push 0.04 /
  // roll 0.01 / punch 0.35 ──
  HanabiProfileData(
    kind: 'uchiage-kiku', label: '打上·菊', family: 'uchiage', mood: 'neutral',
    layout: 'center', block: 'band', enter: 'rise', sing: 'bounce',
    exit: 'ascend', palette: 'kawaii',
    heroSize: 0.1, emphasis: 0.45, tilt: 0, stagger: 0.045,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'kiku', colors: [0, 1, 2]),
    burstAt: 'above', sungBurst: null, launch: true,
    cameraRise: 0.72, cameraPush: 0.04, cameraRoll: 0.01, cameraPunch: 0.35,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.5, color: 'spark', delay: -0.3),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.5, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'ring', placement: 'behind', layer: 'back', scale: 1.1, color: 'spark', delay: 0.05),
    ],
  ),
  HanabiProfileData(
    kind: 'uchiage-botan', label: '打上·牡丹', family: 'uchiage', mood: 'loud',
    layout: 'stagger', block: 'pill', enter: 'rise', sing: 'jump',
    exit: 'ascend', palette: 'festival',
    heroSize: 0.1, emphasis: 0.45, tilt: 0, stagger: 0.045,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.7, 0.46),
    burst: HanabiBurstData(kind: 'botan', colors: [0, 1, 2, 3], count: 96),
    burstAt: 'above',
    sungBurst: HanabiBurstData(kind: 'botan', colors: [0, 1, 2], count: 14, radius: 0.05, duration: 0.8),
    launch: true,
    cameraRise: 0.8, cameraPush: 0.04, cameraRoll: 0.01, cameraPunch: 0.5,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-end', layer: 'back', density: 0.7, color: 'block'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.55, color: 'spark', delay: 0.1),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'back', density: 0.6, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'uchiage-palm', label: '打上·椰', family: 'uchiage', mood: 'neutral',
    layout: 'left', block: 'slant', enter: 'elastic', sing: 'swell',
    exit: 'ascend', palette: 'ocean',
    heroSize: 0.1, emphasis: 0.45, tilt: -0.05, stagger: 0.045,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.42, 0.56, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'palm', colors: [0, 1]),
    burstAt: 'sides', sungBurst: null, launch: true,
    cameraRise: 0.72, cameraPush: 0.04, cameraRoll: 0.01, cameraPunch: 0.35,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'line-start', layer: 'back', density: 0.45, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'underline', placement: 'glyphs', layer: 'back', scale: 1.1, color: 'block'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'around', layer: 'front', density: 0.4, scale: 0.8, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'uchiage-crossette', label: '打上·分裂', family: 'uchiage', mood: 'neutral',
    layout: 'arc', block: 'none', enter: 'wave', sing: 'flash',
    exit: 'ascend', palette: 'night',
    heroSize: 0.095, emphasis: 0.45, tilt: 0, stagger: 0.045,
    outline: true, hardShadow: false,
    region: HanabiRegionData(0.5, 0.54, 0.74, 0.4),
    burst: HanabiBurstData(kind: 'crossette', colors: [0, 2, 3]),
    burstAt: 'above', sungBurst: null, launch: true,
    cameraRise: 0.72, cameraPush: 0.04, cameraRoll: 0.01, cameraPunch: 0.35,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'dash-circle', placement: 'behind', layer: 'back', scale: 1.2, color: 'glow', delay: -0.1),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.7, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.35, color: 'paper', delay: -0.4),
    ],
  ),
  HanabiProfileData(
    kind: 'uchiage-double', label: '打上·锦', family: 'uchiage', mood: 'neutral',
    layout: 'center', block: 'double', enter: 'drop', sing: 'bounce',
    exit: 'scatter', palette: 'gold',
    heroSize: 0.1, emphasis: 0.45, tilt: 0, stagger: 0.045,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'willow-ring', colors: [0, 1, 2]),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.65, cameraPush: 0.04, cameraRoll: 0.01, cameraPunch: 0.35,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back', density: 0.5, scale: 1.2, color: 'glow', delay: 0.05),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.6, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-start', layer: 'back', density: 0.5, color: 'accent'),
    ],
  ),
  // ── 菊 kiku：heroSize 0.13 / emphasis 0.35 / stagger 0.035 / outline,
  // burstAt behind, launch, camera rise 0.55 / push 0.07 / roll 0 /
  // punch 0.5 ──
  HanabiProfileData(
    kind: 'kiku-center', label: '菊·正面', family: 'kiku', mood: 'loud',
    layout: 'center', block: 'none', enter: 'zoom', sing: 'glow',
    exit: 'shrink', palette: 'night',
    heroSize: 0.13, emphasis: 0.35, tilt: 0, stagger: 0.035,
    outline: true, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'kiku', colors: [0, 1, 2, 3], count: 120, radius: 0.36),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.55, cameraPush: 0.07, cameraRoll: 0, cameraPunch: 0.5,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'spokes', placement: 'behind', layer: 'back', density: 0.8, scale: 1.3, color: 'paper', delay: 0.05),
      HanabiOrnamentSpecData(kind: 'ring', placement: 'behind', layer: 'back', density: 0.7, scale: 1.4, color: 'spark', delay: 0.1),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.5, color: 'glow'),
    ],
  ),
  HanabiProfileData(
    kind: 'kiku-ring', label: '菊·輪', family: 'kiku', mood: 'loud',
    layout: 'center', block: 'outline', enter: 'burst', sing: 'flash',
    exit: 'dissolve', palette: 'neon',
    heroSize: 0.13, emphasis: 0.35, tilt: 0, stagger: 0.035,
    outline: true, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'ring', colors: [0, 1, 2], count: 72),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.55, cameraPush: 0.07, cameraRoll: 0, cameraPunch: 0.65,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'ring', placement: 'around', layer: 'back', density: 0.9, scale: 1.2, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'dash-circle', placement: 'behind', layer: 'back', scale: 1.5, color: 'glow', delay: -0.15),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.6, color: 'spark'),
    ],
  ),
  HanabiProfileData(
    kind: 'kiku-spokes', label: '菊·集中线', family: 'kiku', mood: 'neutral',
    layout: 'center', block: 'circle', enter: 'pop', sing: 'bounce',
    exit: 'scatter', palette: 'festival',
    heroSize: 0.11, emphasis: 0.35, tilt: 0, stagger: 0.035,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'kiku', colors: [1, 2, 0]),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.55, cameraPush: 0.07, cameraRoll: 0, cameraPunch: 0.5,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'spokes', placement: 'around', layer: 'back', density: 0.9, scale: 1.1, color: 'block'),
      HanabiOrnamentSpecData(kind: 'shards', placement: 'around', layer: 'front', density: 0.45, color: 'spark', delay: 0.1),
      HanabiOrnamentSpecData(kind: 'ring', placement: 'behind', layer: 'back', density: 0.5, color: 'paper', delay: 0.15),
    ],
  ),
  HanabiProfileData(
    kind: 'kiku-halo', label: '菊·光冠', family: 'kiku', mood: 'neutral',
    layout: 'arc', block: 'tile', enter: 'spiral', sing: 'swell',
    exit: 'ascend', palette: 'gold',
    heroSize: 0.1, emphasis: 0.35, tilt: 0, stagger: 0.035,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.54, 0.74, 0.4),
    burst: HanabiBurstData(kind: 'kamuro', colors: [0, 1], radius: 0.32),
    burstAt: 'above', sungBurst: null, launch: true,
    cameraRise: 0.55, cameraPush: 0.05, cameraRoll: 0.012, cameraPunch: 0.5,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'dash-circle', placement: 'behind', layer: 'back', scale: 1.3, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'orbit', placement: 'around', layer: 'front', density: 0.6, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.4, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'kiku-marker', label: '菊·荧光', family: 'kiku', mood: 'neutral',
    layout: 'right', block: 'marker', enter: 'wipe', sing: 'underline',
    exit: 'slide', palette: 'ocean',
    heroSize: 0.1, emphasis: 0.35, tilt: 0, stagger: 0.05,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.58, 0.46, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'kiku', colors: [0, 2]),
    burstAt: 'sky', sungBurst: null, launch: true,
    cameraRise: 0.55, cameraPush: 0.03, cameraRoll: 0, cameraPunch: 0.25,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'ring', placement: 'line-start', layer: 'back', density: 0.5, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'spokes', placement: 'corners', layer: 'back', density: 0.5, scale: 0.8, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'front', density: 0.6, color: 'accent'),
    ],
  ),
  // ── 牡丹 botan：heroSize 0.11 / emphasis 0.6 / stagger 0.05 /
  // hardShadow, burstAt behind, launch false, camera rise 0.5 / push 0.05 /
  // roll 0 / punch 0.6 ──
  HanabiProfileData(
    kind: 'botan-band', label: '牡丹·色带', family: 'botan', mood: 'loud',
    layout: 'center', block: 'band', enter: 'stamp', sing: 'jump',
    exit: 'shrink', palette: 'festival',
    heroSize: 0.12, emphasis: 0.6, tilt: 0, stagger: 0.05,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'botan', colors: [0, 1, 2, 3], count: 110),
    burstAt: 'behind', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.05, cameraRoll: 0, cameraPunch: 0.8,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'halftone', placement: 'behind', layer: 'back', density: 0.7, scale: 1.3, color: 'block'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.6, color: 'spark', delay: 0.05),
      HanabiOrnamentSpecData(kind: 'squares', placement: 'around', layer: 'back', density: 0.5, color: 'accent'),
    ],
  ),
  HanabiProfileData(
    kind: 'botan-tile', label: '牡丹·方块', family: 'botan', mood: 'neutral',
    layout: 'stagger', block: 'tile', enter: 'pop', sing: 'color',
    exit: 'scatter', palette: 'pastel',
    heroSize: 0.11, emphasis: 0.6, tilt: 0, stagger: 0.05,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.7, 0.46),
    burst: HanabiBurstData(kind: 'botan', colors: [1, 2, 3]),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'botan', colors: [0, 1, 2, 3], count: 10, radius: 0.05, duration: 0.8),
    launch: false,
    cameraRise: 0.5, cameraPush: 0.05, cameraRoll: 0, cameraPunch: 0.4,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'squares', placement: 'corners', layer: 'back', density: 0.6, color: 'block'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.4, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'around', layer: 'front', density: 0.5, scale: 0.8, color: 'accent'),
    ],
  ),
  HanabiProfileData(
    kind: 'botan-double', label: '牡丹·心', family: 'botan', mood: 'loud',
    layout: 'left', block: 'double', enter: 'stamp', sing: 'bounce',
    exit: 'blink', palette: 'sakura',
    heroSize: 0.11, emphasis: 0.6, tilt: -0.04, stagger: 0.05,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.42, 0.56, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'heart', colors: [0, 2]),
    burstAt: 'sides', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.05, cameraRoll: 0, cameraPunch: 0.6,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'halftone', placement: 'behind', layer: 'back', density: 0.6, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'stamp', placement: 'line-end', layer: 'front', scale: 1.1, color: 'accent', delay: 0.3),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.5, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'botan-split', label: '牡丹·双色', family: 'botan', mood: 'loud',
    layout: 'diagonal', block: 'split', enter: 'flip', sing: 'jump',
    exit: 'slide', palette: 'neon',
    heroSize: 0.11, emphasis: 0.6, tilt: -0.12, stagger: 0.05,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.5),
    burst: HanabiBurstData(kind: 'botan', colors: [0, 1]),
    burstAt: 'above', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.05, cameraRoll: 0.02, cameraPunch: 0.6,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'shards', placement: 'around', layer: 'front', density: 0.55, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-end', layer: 'back', density: 0.7, color: 'block'),
      HanabiOrnamentSpecData(kind: 'zigzag', placement: 'around', layer: 'back', density: 0.6, color: 'accent'),
    ],
  ),
  HanabiProfileData(
    kind: 'botan-circle', label: '牡丹·丸', family: 'botan', mood: 'neutral',
    layout: 'scatter', block: 'circle', enter: 'pop', sing: 'bounce',
    exit: 'shrink', palette: 'pastel',
    heroSize: 0.09, emphasis: 0.8, tilt: 0, stagger: 0.05,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.78, 0.56),
    burst: HanabiBurstData(kind: 'star', colors: [0, 1, 3]),
    burstAt: 'sky', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.05, cameraRoll: 0, cameraPunch: 0.35,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'cross', placement: 'screen', layer: 'back', density: 0.5, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'around', layer: 'front', density: 0.5, color: 'block'),
      HanabiOrnamentSpecData(kind: 'orbit', placement: 'around', layer: 'back', density: 0.5, color: 'accent'),
    ],
  ),
  // ── 柳 yanagi：heroSize 0.085 / emphasis 0.2 / stagger 0.09,
  // burstAt above, launch, camera rise 0.35 / push 0.025 / roll 0.006 /
  // punch 0 ──
  HanabiProfileData(
    kind: 'yanagi-shidare', label: '柳·枝垂', family: 'yanagi', mood: 'quiet',
    layout: 'vertical', block: 'none', enter: 'drop', sing: 'glow',
    exit: 'fall', palette: 'night',
    heroSize: 0.085, emphasis: 0.2, tilt: 0, stagger: 0.09,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.34, 0.72),
    burst: HanabiBurstData(kind: 'yanagi', colors: [0, 1]),
    burstAt: 'above', sungBurst: null, launch: true,
    cameraRise: 0.35, cameraPush: 0.025, cameraRoll: 0.006, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'petals', placement: 'screen', layer: 'front', density: 0.3, color: 'glow', delay: 0.4),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'back', density: 0.5, scale: 0.8, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.35, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'yanagi-kamuro', label: '柳·金冠', family: 'yanagi', mood: 'quiet',
    layout: 'vertical-split', block: 'outline', enter: 'wipe', sing: 'glow',
    exit: 'fall', palette: 'gold',
    heroSize: 0.085, emphasis: 0.2, tilt: 0, stagger: 0.09,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.46, 0.72),
    burst: HanabiBurstData(kind: 'kamuro', colors: [0, 1, 2], duration: 4),
    burstAt: 'above', sungBurst: null, launch: true,
    cameraRise: 0.35, cameraPush: 0.025, cameraRoll: 0.006, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'back', scale: 1.05, color: 'accent', delay: 0.1),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.4, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'wave', placement: 'behind', layer: 'back', density: 0.35, color: 'spark'),
    ],
  ),
  HanabiProfileData(
    kind: 'yanagi-ame', label: '柳·雨', family: 'yanagi', mood: 'quiet',
    layout: 'vertical', block: 'marker', enter: 'wave', sing: 'underline',
    exit: 'fall', palette: 'ocean',
    heroSize: 0.085, emphasis: 0.2, tilt: 0, stagger: 0.09,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.62, 0.5, 0.3, 0.72),
    burst: HanabiBurstData(kind: 'willow-ring', colors: [0, 2], count: 80),
    burstAt: 'above', sungBurst: null, launch: true,
    cameraRise: 0.35, cameraPush: 0.025, cameraRoll: 0.006, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'wave', placement: 'screen', layer: 'back', density: 0.4, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.3, scale: 0.8, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'line-end', layer: 'front', density: 0.5, color: 'spark'),
    ],
  ),
  HanabiProfileData(
    kind: 'yanagi-kaze', label: '柳·风', family: 'yanagi', mood: 'quiet',
    layout: 'right', block: 'none', enter: 'drop', sing: 'swell',
    exit: 'fall', palette: 'sakura',
    heroSize: 0.08, emphasis: 0.2, tilt: 0, stagger: 0.07,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.58, 0.46, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'yanagi', colors: [0, 1, 3]),
    burstAt: 'sky', sungBurst: null, launch: true,
    cameraRise: 0.35, cameraPush: 0.025, cameraRoll: 0.006, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'petals', placement: 'screen', layer: 'front', density: 0.5, color: 'block'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.35, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'wave', placement: 'line-start', layer: 'back', density: 0.4, color: 'accent'),
    ],
  ),
  HanabiProfileData(
    kind: 'yanagi-palm', label: '柳·椰影', family: 'yanagi', mood: 'quiet',
    layout: 'vertical-split', block: 'pill', enter: 'rise', sing: 'color',
    exit: 'dissolve', palette: 'kawaii',
    heroSize: 0.085, emphasis: 0.2, tilt: 0, stagger: 0.09,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.46, 0.72),
    burst: HanabiBurstData(kind: 'palm', colors: [0, 2], duration: 2.8),
    burstAt: 'sides', sungBurst: null, launch: true,
    cameraRise: 0.35, cameraPush: 0.025, cameraRoll: 0.006, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'back', color: 'paper', delay: 0.1),
      HanabiOrnamentSpecData(kind: 'petals', placement: 'screen', layer: 'front', density: 0.25, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'dash-circle', placement: 'behind', layer: 'back', scale: 1.3, color: 'glow'),
    ],
  ),
  // ── 千輪 senrin：heroSize 0.09 / emphasis 0.7 / stagger 0.03 /
  // hardShadow, burstAt behind, sungBurst small senrin (count 16,
  // radius 0.06), launch false, camera rise 0.45 / push 0.04 /
  // roll 0.012 / punch 0.4 ──
  HanabiProfileData(
    kind: 'senrin-scatter', label: '千輪·散', family: 'senrin', mood: 'loud',
    layout: 'scatter', block: 'pill', enter: 'pop', sing: 'jump',
    exit: 'scatter', palette: 'festival',
    heroSize: 0.09, emphasis: 0.7, tilt: 0, stagger: 0.03,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.78, 0.56),
    burst: HanabiBurstData(kind: 'senrin', colors: [0, 1, 2, 3]),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'senrin', colors: [0, 1, 2, 3], count: 16, radius: 0.06, duration: 0.8),
    launch: false,
    cameraRise: 0.45, cameraPush: 0.04, cameraRoll: 0.012, cameraPunch: 0.4,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.6, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'around', layer: 'back', density: 0.6, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.5, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'senrin-stagger', label: '千輪·阶', family: 'senrin', mood: 'neutral',
    layout: 'stagger', block: 'tile', enter: 'burst', sing: 'bounce',
    exit: 'shrink', palette: 'neon',
    heroSize: 0.09, emphasis: 0.7, tilt: 0, stagger: 0.03,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.7, 0.46),
    burst: HanabiBurstData(kind: 'senrin', colors: [1, 2, 3]),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'senrin', colors: [0, 1, 2, 3], count: 16, radius: 0.06, duration: 0.8),
    launch: false,
    cameraRise: 0.45, cameraPush: 0.04, cameraRoll: 0.012, cameraPunch: 0.4,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'squares', placement: 'around', layer: 'back', density: 0.5, color: 'block'),
      HanabiOrnamentSpecData(kind: 'shards', placement: 'around', layer: 'front', density: 0.45, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.4, color: 'glow'),
    ],
  ),
  HanabiProfileData(
    kind: 'senrin-strobe', label: '千輪·点滅', family: 'senrin', mood: 'neutral',
    layout: 'scatter', block: 'circle', enter: 'spin', sing: 'flash',
    exit: 'blink', palette: 'pastel',
    heroSize: 0.09, emphasis: 0.7, tilt: 0, stagger: 0.03,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.78, 0.56),
    burst: HanabiBurstData(kind: 'strobe', colors: [0, 1, 2, 3]),
    burstAt: 'sky',
    sungBurst: HanabiBurstData(kind: 'strobe', colors: [0, 1, 2, 3], count: 14, radius: 0.05, duration: 0.8, twinkle: 1),
    launch: false,
    cameraRise: 0.45, cameraPush: 0.04, cameraRoll: 0.012, cameraPunch: 0.4,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'cross', placement: 'screen', layer: 'back', density: 0.5, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'orbit', placement: 'around', layer: 'front', density: 0.5, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'back', density: 0.5, color: 'accent'),
    ],
  ),
  HanabiProfileData(
    kind: 'senrin-hachi', label: '千輪·蜂', family: 'senrin', mood: 'loud',
    layout: 'diagonal', block: 'stair', enter: 'spin', sing: 'shake',
    exit: 'scatter', palette: 'festival',
    heroSize: 0.09, emphasis: 0.7, tilt: -0.1, stagger: 0.03,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.5),
    burst: HanabiBurstData(kind: 'hachi', colors: [0, 1, 2]),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'hachi', colors: [0, 1, 2], count: 12, radius: 0.05, duration: 0.8),
    launch: false,
    cameraRise: 0.45, cameraPush: 0.04, cameraRoll: 0.02, cameraPunch: 0.55,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'zigzag', placement: 'around', layer: 'back', density: 0.7, color: 'block'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.5, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-end', layer: 'front', density: 0.5, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'senrin-heart', label: '千輪·心', family: 'senrin', mood: 'neutral',
    layout: 'arc', block: 'pill', enter: 'pop', sing: 'bounce',
    exit: 'shrink', palette: 'sakura',
    heroSize: 0.09, emphasis: 0.7, tilt: 0, stagger: 0.03,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.54, 0.74, 0.4),
    burst: HanabiBurstData(kind: 'heart', colors: [0, 1]),
    burstAt: 'above',
    sungBurst: HanabiBurstData(kind: 'heart', colors: [0, 2], count: 12, radius: 0.05, duration: 0.8),
    launch: false,
    cameraRise: 0.45, cameraPush: 0.04, cameraRoll: 0.012, cameraPunch: 0.4,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'petals', placement: 'screen', layer: 'front', density: 0.45, color: 'block'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'around', layer: 'front', density: 0.35, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.4, color: 'paper'),
    ],
  ),
  // ── 星屑 hoshikuzu：heroSize 0.085 / emphasis 0.3 / stagger 0.07,
  // burstAt sky, sungBurst small star (count 10, radius 0.04,
  // duration 1), launch false, camera rise 0.4 / push 0.03 /
  // roll 0.008 / punch 0 ──
  HanabiProfileData(
    kind: 'hoshikuzu-star', label: '星屑·星', family: 'hoshikuzu', mood: 'quiet',
    layout: 'center', block: 'none', enter: 'spiral', sing: 'glow',
    exit: 'dissolve', palette: 'night',
    heroSize: 0.085, emphasis: 0.3, tilt: 0, stagger: 0.07,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'star', colors: [0, 2]),
    burstAt: 'above',
    sungBurst: HanabiBurstData(kind: 'star', colors: [0, 1, 2], count: 10, radius: 0.04, duration: 1),
    launch: false,
    cameraRise: 0.4, cameraPush: 0.03, cameraRoll: 0.008, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.7, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.5, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'orbit', placement: 'around', layer: 'back', density: 0.4, scale: 1.2, color: 'spark'),
    ],
  ),
  HanabiProfileData(
    kind: 'hoshikuzu-orbit', label: '星屑·轨道', family: 'hoshikuzu', mood: 'quiet',
    layout: 'arc', block: 'outline', enter: 'zoom', sing: 'glow',
    exit: 'dissolve', palette: 'ocean',
    heroSize: 0.085, emphasis: 0.3, tilt: 0, stagger: 0.07,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.54, 0.74, 0.4),
    burst: HanabiBurstData(kind: 'strobe', colors: [0, 1, 2], count: 56),
    burstAt: 'sky',
    sungBurst: HanabiBurstData(kind: 'star', colors: [0, 1, 2], count: 10, radius: 0.04, duration: 1),
    launch: false,
    cameraRise: 0.4, cameraPush: 0.03, cameraRoll: 0.008, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'orbit', placement: 'around', layer: 'front', density: 0.7, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'dash-circle', placement: 'behind', layer: 'back', scale: 1.4, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'around', layer: 'front', density: 0.4, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'hoshikuzu-dust', label: '星屑·尘', family: 'hoshikuzu', mood: 'quiet',
    layout: 'vertical', block: 'circle', enter: 'wave', sing: 'glow',
    exit: 'dissolve', palette: 'pastel',
    heroSize: 0.085, emphasis: 0.3, tilt: 0, stagger: 0.07,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.34, 0.72),
    burst: HanabiBurstData(kind: 'ring', colors: [0, 1], count: 48, radius: 0.2),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'star', colors: [0, 1, 2], count: 10, radius: 0.04, duration: 1),
    launch: false,
    cameraRise: 0.4, cameraPush: 0.03, cameraRoll: 0.008, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'back', density: 0.6, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'screen', layer: 'front', density: 0.45, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'petals', placement: 'screen', layer: 'front', density: 0.2, scale: 0.7, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'hoshikuzu-line', label: '星屑·点线', family: 'hoshikuzu', mood: 'quiet',
    layout: 'left', block: 'pill', enter: 'zoom', sing: 'none',
    exit: 'dissolve', palette: 'neon',
    heroSize: 0.085, emphasis: 0.3, tilt: 0, stagger: 0.07,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.42, 0.56, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'crossette', colors: [0, 1]),
    burstAt: 'sky',
    sungBurst: HanabiBurstData(kind: 'star', colors: [0, 1, 2], count: 10, radius: 0.04, duration: 1),
    launch: false,
    cameraRise: 0.4, cameraPush: 0.03, cameraRoll: 0.008, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'line-end', layer: 'back', density: 0.7, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.5, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'corners', layer: 'back', density: 0.4, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'hoshikuzu-veil', label: '星屑·纱', family: 'hoshikuzu', mood: 'quiet',
    layout: 'stagger', block: 'none', enter: 'spiral', sing: 'color',
    exit: 'ascend', palette: 'sakura',
    heroSize: 0.085, emphasis: 0.3, tilt: 0, stagger: 0.07,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.7, 0.46),
    burst: HanabiBurstData(kind: 'kamuro', colors: [0, 1, 3], count: 90),
    burstAt: 'sky',
    sungBurst: HanabiBurstData(kind: 'star', colors: [0, 1, 2], count: 10, radius: 0.04, duration: 1),
    launch: false,
    cameraRise: 0.4, cameraPush: 0.03, cameraRoll: 0.008, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.6, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'wave', placement: 'behind', layer: 'back', density: 0.4, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'orbit', placement: 'around', layer: 'back', density: 0.35, color: 'spark'),
    ],
  ),
  // ── 帯 obi：heroSize 0.09 / emphasis 0.4 / stagger 0.04,
  // burstAt sides, launch false, camera rise 0.5 / push 0.02 / roll 0 /
  // punch 0.2 ──
  HanabiProfileData(
    kind: 'obi-band', label: '帯·横带', family: 'obi', mood: 'neutral',
    layout: 'left', block: 'band', enter: 'wipe', sing: 'underline',
    exit: 'slide', palette: 'festival',
    heroSize: 0.09, emphasis: 0.4, tilt: 0, stagger: 0.04,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.42, 0.56, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'ring', colors: [0, 1]),
    burstAt: 'sides', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.02, cameraRoll: 0, cameraPunch: 0.2,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'zigzag', placement: 'line-end', layer: 'back', density: 0.6, color: 'block'),
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-start', layer: 'back', density: 0.5, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'underline', placement: 'glyphs', layer: 'front', color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'obi-ticket', label: '帯·票据', family: 'obi', mood: 'neutral',
    layout: 'center', block: 'ticket', enter: 'flip', sing: 'color',
    exit: 'slide', palette: 'pastel',
    heroSize: 0.09, emphasis: 0.4, tilt: 0, stagger: 0.04,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'botan', colors: [0, 2], count: 64),
    burstAt: 'above', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.02, cameraRoll: 0, cameraPunch: 0.2,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'back', color: 'accent'),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'line-end', layer: 'back', density: 0.5, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'stamp', placement: 'line-start', layer: 'front', scale: 0.9, color: 'accent', delay: 0.35),
    ],
  ),
  HanabiProfileData(
    kind: 'obi-slant', label: '帯·斜块', family: 'obi', mood: 'loud',
    layout: 'diagonal', block: 'slant', enter: 'wipe', sing: 'underline',
    exit: 'slide', palette: 'neon',
    heroSize: 0.09, emphasis: 0.4, tilt: -0.14, stagger: 0.04,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.5),
    burst: HanabiBurstData(kind: 'palm', colors: [0, 1, 2]),
    burstAt: 'sides', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.02, cameraRoll: 0, cameraPunch: 0.45,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-end', layer: 'front', density: 0.7, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.5, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'zigzag', placement: 'around', layer: 'back', density: 0.5, color: 'block'),
    ],
  ),
  HanabiProfileData(
    kind: 'obi-marker', label: '帯·荧光笔', family: 'obi', mood: 'neutral',
    layout: 'stagger', block: 'marker', enter: 'type', sing: 'underline',
    exit: 'blink', palette: 'ocean',
    heroSize: 0.09, emphasis: 0.4, tilt: 0, stagger: 0.04,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.7, 0.46),
    burst: HanabiBurstData(kind: 'star', colors: [0, 1]),
    burstAt: 'sky', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.02, cameraRoll: 0, cameraPunch: 0.2,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'underline', placement: 'glyphs', layer: 'back', scale: 1.2, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'squares', placement: 'corners', layer: 'back', density: 0.5, color: 'block'),
      HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'front', scale: 1.1, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'obi-stair', label: '帯·阶梯', family: 'obi', mood: 'neutral',
    layout: 'right', block: 'stair', enter: 'stretch', sing: 'jump',
    exit: 'slide', palette: 'gold',
    heroSize: 0.09, emphasis: 0.4, tilt: 0, stagger: 0.04,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.58, 0.46, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'crossette', colors: [0, 1, 3]),
    burstAt: 'sides', sungBurst: null, launch: false,
    cameraRise: 0.5, cameraPush: 0.02, cameraRoll: 0, cameraPunch: 0.2,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'squares', placement: 'around', layer: 'back', density: 0.55, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'halftone', placement: 'behind', layer: 'back', density: 0.5, color: 'block'),
      HanabiOrnamentSpecData(kind: 'chevrons', placement: 'line-start', layer: 'front', density: 0.5, color: 'paper'),
    ],
  ),
  // ── 閃光 senko：heroSize 0.1 / emphasis 0.5 / stagger 0.025 /
  // hardShadow, burstAt behind, launch false, camera rise 0.6 /
  // push 0.06 / roll 0.015 / punch 0.7 ──
  HanabiProfileData(
    kind: 'senko-glitch', label: '閃光·故障', family: 'senko', mood: 'loud',
    layout: 'center', block: 'split', enter: 'glitch', sing: 'shake',
    exit: 'blink', palette: 'neon',
    heroSize: 0.1, emphasis: 0.5, tilt: 0, stagger: 0.025,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'strobe', colors: [0, 1, 2, 3]),
    burstAt: 'behind', sungBurst: null, launch: false,
    cameraRise: 0.6, cameraPush: 0.06, cameraRoll: 0.015, cameraPunch: 0.7,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.7, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'shards', placement: 'around', layer: 'front', density: 0.5, color: 'block'),
      HanabiOrnamentSpecData(kind: 'squares', placement: 'around', layer: 'back', density: 0.5, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'senko-scramble', label: '閃光·乱码', family: 'senko', mood: 'neutral',
    layout: 'left', block: 'outline', enter: 'scramble', sing: 'flash',
    exit: 'blink', palette: 'mono',
    heroSize: 0.1, emphasis: 0.5, tilt: 0, stagger: 0.025,
    outline: true, hardShadow: false,
    region: HanabiRegionData(0.42, 0.56, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'hachi', colors: [0, 1]),
    burstAt: 'sides', sungBurst: null, launch: false,
    cameraRise: 0.6, cameraPush: 0.06, cameraRoll: 0.015, cameraPunch: 0.4,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'back', color: 'paper'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'corners', layer: 'front', density: 0.5, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'line-end', layer: 'back', density: 0.5, color: 'glow'),
    ],
  ),
  HanabiProfileData(
    kind: 'senko-strobe', label: '閃光·频闪', family: 'senko', mood: 'loud',
    layout: 'scatter', block: 'tile', enter: 'glitch', sing: 'flash',
    exit: 'scatter', palette: 'kawaii',
    heroSize: 0.1, emphasis: 0.5, tilt: 0, stagger: 0.025,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.78, 0.56),
    burst: HanabiBurstData(kind: 'mine', colors: [0, 1, 2]),
    burstAt: 'sky',
    sungBurst: HanabiBurstData(kind: 'strobe', colors: [0, 1], count: 10, radius: 0.05, duration: 0.8, twinkle: 1),
    launch: false,
    cameraRise: 0.6, cameraPush: 0.06, cameraRoll: 0.015, cameraPunch: 0.7,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.8, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'zigzag', placement: 'around', layer: 'front', density: 0.5, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.5, color: 'glow'),
    ],
  ),
  HanabiProfileData(
    kind: 'senko-stretch', label: '閃光·拉伸', family: 'senko', mood: 'loud',
    layout: 'center', block: 'slant', enter: 'stretch', sing: 'shake',
    exit: 'shrink', palette: 'neon',
    heroSize: 0.1, emphasis: 0.5, tilt: -0.06, stagger: 0.025,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'crossette', colors: [0, 2, 3]),
    burstAt: 'behind', sungBurst: null, launch: false,
    cameraRise: 0.6, cameraPush: 0.06, cameraRoll: 0.015, cameraPunch: 0.7,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'spokes', placement: 'around', layer: 'back', density: 0.8, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'front', density: 0.5, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'shards', placement: 'around', layer: 'back', density: 0.4, color: 'block'),
    ],
  ),
  HanabiProfileData(
    kind: 'senko-type', label: '閃光·打字', family: 'senko', mood: 'neutral',
    layout: 'right', block: 'ticket', enter: 'scramble', sing: 'none',
    exit: 'blink', palette: 'mono',
    heroSize: 0.1, emphasis: 0.5, tilt: 0, stagger: 0.025,
    outline: false, hardShadow: true,
    region: HanabiRegionData(0.58, 0.46, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'ring', colors: [0, 1], count: 48),
    burstAt: 'above', sungBurst: null, launch: false,
    cameraRise: 0.6, cameraPush: 0.06, cameraRoll: 0, cameraPunch: 0.3,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'line-start', layer: 'back', density: 0.6, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'front', scale: 1.08, color: 'accent'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'screen', layer: 'back', density: 0.35, color: 'glow'),
    ],
  ),
  // ── 線香 senkohanabi：heroSize 0.08 / emphasis 0.2 / stagger 0.08,
  // burstAt behind, sungBurst small hachi (count 12, radius 0.035,
  // duration 0.6, trail 0.4, twinkle 0.8), launch false, camera rise 0.3 /
  // push 0.02 / roll 0.004 / punch 0 ──
  HanabiProfileData(
    kind: 'senkohanabi-hachi', label: '線香·火花', family: 'senkohanabi', mood: 'quiet',
    layout: 'vertical', block: 'none', enter: 'type', sing: 'glow',
    exit: 'fall', palette: 'gold',
    heroSize: 0.08, emphasis: 0.2, tilt: 0, stagger: 0.08,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.62, 0.5, 0.3, 0.72),
    burst: HanabiBurstData(kind: 'hachi', colors: [0, 1], count: 36, radius: 0.14),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'hachi', colors: [0, 1], count: 12, radius: 0.035, duration: 0.6, trail: 0.4, twinkle: 0.8),
    launch: false,
    cameraRise: 0.3, cameraPush: 0.02, cameraRoll: 0.004, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.6, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.35, scale: 0.7, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'back', density: 0.4, scale: 0.7, color: 'accent'),
    ],
  ),
  HanabiProfileData(
    kind: 'senkohanabi-tama', label: '線香·火玉', family: 'senkohanabi', mood: 'quiet',
    layout: 'center', block: 'none', enter: 'split', sing: 'glow',
    exit: 'dissolve', palette: 'night',
    heroSize: 0.085, emphasis: 0.2, tilt: 0, stagger: 0.08,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.74, 0.34),
    burst: HanabiBurstData(kind: 'botan', colors: [0, 1], count: 40, radius: 0.12, duration: 1.2),
    burstAt: 'above',
    sungBurst: HanabiBurstData(kind: 'hachi', colors: [0, 1], count: 12, radius: 0.035, duration: 0.6, trail: 0.4, twinkle: 0.8),
    launch: false,
    cameraRise: 0.3, cameraPush: 0.02, cameraRoll: 0.004, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.5, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'around', layer: 'front', density: 0.3, scale: 0.7, color: 'glow'),
    ],
  ),
  HanabiProfileData(
    kind: 'senkohanabi-matsuba', label: '線香·松葉', family: 'senkohanabi', mood: 'quiet',
    layout: 'left', block: 'circle', enter: 'elastic', sing: 'swell',
    exit: 'dissolve', palette: 'gold',
    heroSize: 0.08, emphasis: 0.2, tilt: 0, stagger: 0.08,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.42, 0.56, 0.6, 0.34),
    burst: HanabiBurstData(kind: 'crossette', colors: [0, 1], count: 28, radius: 0.15),
    burstAt: 'sides',
    sungBurst: HanabiBurstData(kind: 'hachi', colors: [0, 1], count: 12, radius: 0.035, duration: 0.6, trail: 0.4, twinkle: 0.8),
    launch: false,
    cameraRise: 0.3, cameraPush: 0.02, cameraRoll: 0.004, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front', density: 0.45, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'cross', placement: 'around', layer: 'back', density: 0.35, scale: 0.7, color: 'glow'),
    ],
  ),
  HanabiProfileData(
    kind: 'senkohanabi-chiri', label: '線香·散菊', family: 'senkohanabi', mood: 'quiet',
    layout: 'arc', block: 'marker', enter: 'flip', sing: 'underline',
    exit: 'fall', palette: 'sakura',
    heroSize: 0.08, emphasis: 0.2, tilt: 0, stagger: 0.08,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.54, 0.74, 0.4),
    burst: HanabiBurstData(kind: 'yanagi', colors: [0, 1], count: 40, radius: 0.18),
    burstAt: 'above',
    sungBurst: HanabiBurstData(kind: 'hachi', colors: [0, 1], count: 12, radius: 0.035, duration: 0.6, trail: 0.4, twinkle: 0.8),
    launch: false,
    cameraRise: 0.3, cameraPush: 0.02, cameraRoll: 0.004, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'petals', placement: 'screen', layer: 'front', density: 0.35, color: 'block'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.4, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'senkohanabi-tsubomi', label: '線香·蕾', family: 'senkohanabi', mood: 'quiet',
    layout: 'vertical-split', block: 'none', enter: 'split', sing: 'glow',
    exit: 'fall', palette: 'kawaii',
    heroSize: 0.08, emphasis: 0.2, tilt: 0, stagger: 0.08,
    outline: false, hardShadow: false,
    region: HanabiRegionData(0.5, 0.5, 0.46, 0.72),
    burst: HanabiBurstData(kind: 'strobe', colors: [0, 1], count: 30, radius: 0.14),
    burstAt: 'behind',
    sungBurst: HanabiBurstData(kind: 'hachi', colors: [0, 1], count: 12, radius: 0.035, duration: 0.6, trail: 0.4, twinkle: 0.8),
    launch: false,
    cameraRise: 0.3, cameraPush: 0.02, cameraRoll: 0.004, cameraPunch: 0,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'dots-line', placement: 'glyphs', layer: 'back', density: 0.5, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'glints', placement: 'glyphs', layer: 'front', density: 0.5, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'dash-circle', placement: 'behind', layer: 'back', density: 0.4, scale: 0.9, color: 'paper'),
    ],
  ),
  // ── 尺玉 shakudama：heroSize 0.19 / emphasis 0.25 / stagger 0.06 /
  // outline + hardShadow, burstAt behind, launch, camera rise 0.85 /
  // push 0.09 / roll 0 / punch 0.9 ──
  HanabiProfileData(
    kind: 'shakudama-kamuro', label: '尺玉·金冠', family: 'shakudama', mood: 'loud',
    layout: 'center', block: 'none', enter: 'stamp', sing: 'none',
    exit: 'shrink', palette: 'gold',
    heroSize: 0.19, emphasis: 0.25, tilt: 0, stagger: 0.06,
    outline: true, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.8, 0.52),
    burst: HanabiBurstData(kind: 'kamuro', colors: [0, 1, 2], count: 160, radius: 0.48, duration: 4.2),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.85, cameraPush: 0.09, cameraRoll: 0, cameraPunch: 0.9,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back', density: 0.8, scale: 1.5, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'ring', placement: 'behind', layer: 'back', density: 0.6, scale: 1.6, color: 'accent', delay: 0.1),
      HanabiOrnamentSpecData(kind: 'spokes', placement: 'around', layer: 'front', density: 0.5, scale: 1.3, color: 'paper'),
    ],
  ),
  HanabiProfileData(
    kind: 'shakudama-nishiki', label: '尺玉·锦', family: 'shakudama', mood: 'loud',
    layout: 'center', block: 'double', enter: 'zoom', sing: 'swell',
    exit: 'scatter', palette: 'festival',
    heroSize: 0.17, emphasis: 0.25, tilt: 0, stagger: 0.06,
    outline: true, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.8, 0.52),
    burst: HanabiBurstData(kind: 'willow-ring', colors: [0, 1, 2, 3], count: 150, radius: 0.46),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.85, cameraPush: 0.09, cameraRoll: 0, cameraPunch: 0.9,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back', density: 0.6, scale: 1.4, color: 'block'),
      HanabiOrnamentSpecData(kind: 'stamp', placement: 'line-end', layer: 'front', scale: 1.2, color: 'accent', delay: 0.4),
      HanabiOrnamentSpecData(kind: 'ring', placement: 'around', layer: 'back', density: 0.7, scale: 1.3, color: 'spark'),
    ],
  ),
  HanabiProfileData(
    kind: 'shakudama-asahi', label: '尺玉·旭日', family: 'shakudama', mood: 'loud',
    layout: 'center', block: 'circle', enter: 'burst', sing: 'flash',
    exit: 'shrink', palette: 'festival',
    heroSize: 0.19, emphasis: 0.25, tilt: 0, stagger: 0.06,
    outline: true, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.8, 0.52),
    burst: HanabiBurstData(kind: 'kamuro', colors: [1, 0], count: 140, radius: 0.44),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.85, cameraPush: 0.09, cameraRoll: 0, cameraPunch: 0.9,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back', density: 0.9, scale: 1.6, color: 'block'),
      HanabiOrnamentSpecData(kind: 'spokes', placement: 'behind', layer: 'back', density: 0.6, scale: 1.4, color: 'paper'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.5, color: 'spark', delay: 0.2),
    ],
  ),
  HanabiProfileData(
    kind: 'shakudama-heart', label: '尺玉·心', family: 'shakudama', mood: 'loud',
    layout: 'center', block: 'tile', enter: 'stretch', sing: 'jump',
    exit: 'scatter', palette: 'sakura',
    heroSize: 0.17, emphasis: 0.25, tilt: 0, stagger: 0.06,
    outline: true, hardShadow: true,
    region: HanabiRegionData(0.5, 0.5, 0.8, 0.52),
    burst: HanabiBurstData(kind: 'heart', colors: [0, 1, 3], count: 110, radius: 0.36),
    burstAt: 'behind', sungBurst: null, launch: true,
    cameraRise: 0.85, cameraPush: 0.09, cameraRoll: 0, cameraPunch: 0.9,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'stamp', placement: 'line-start', layer: 'front', scale: 1.3, color: 'accent', delay: 0.3),
      HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back', density: 0.5, scale: 1.3, color: 'glow'),
      HanabiOrnamentSpecData(kind: 'confetti', placement: 'screen', layer: 'front', density: 0.55, color: 'block'),
    ],
  ),
  HanabiProfileData(
    kind: 'shakudama-mine', label: '尺玉·速射', family: 'shakudama', mood: 'loud',
    layout: 'left', block: 'split', enter: 'stamp', sing: 'shake',
    exit: 'scatter', palette: 'neon',
    heroSize: 0.16, emphasis: 0.25, tilt: -0.05, stagger: 0.06,
    outline: true, hardShadow: true,
    region: HanabiRegionData(0.44, 0.52, 0.68, 0.5),
    burst: HanabiBurstData(kind: 'mine', colors: [0, 1, 2, 3], count: 120),
    burstAt: 'sky', sungBurst: null, launch: true,
    cameraRise: 0.85, cameraPush: 0.09, cameraRoll: 0, cameraPunch: 0.9,
    ornaments: [
      HanabiOrnamentSpecData(kind: 'streaks', placement: 'screen', layer: 'back', density: 0.8, color: 'spark'),
      HanabiOrnamentSpecData(kind: 'shards', placement: 'around', layer: 'front', density: 0.6, color: 'block'),
      HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back', density: 0.5, scale: 1.3, color: 'accent'),
    ],
  ),
];

/// 全部 50 种 kind（蓝本 `HANABI_KINDS`）。
List<String> get kHanabiProfileKinds =>
    kHanabiProfiles.map((p) => p.kind).toList(growable: false);

/// 间奏偏向的族（蓝本 `BRIDGE_FAMILIES`）。
const List<String> kHanabiBridgeFamilies = <String>[
  'senrin',
  'uchiage',
  'kiku',
  'shakudama',
];

/// 段落 mood 过滤（蓝本 `MOODS_BY_KIND`；break 不过滤）。
const Map<String, List<String>> kHanabiMoodsByParagraphKind =
    <String, List<String>>{
  'chorus': ['loud', 'neutral'],
  'lift': ['loud', 'neutral'],
  'verse': ['neutral', 'quiet'],
  'breath': ['quiet', 'neutral'],
  'outro': ['quiet', 'neutral'],
};

/// 取一条预设；未知 kind 退回第一种（蓝本 `profileOf`）。
HanabiProfileData hanabiProfileOf(String kind) {
  for (final profile in kHanabiProfiles) {
    if (profile.kind == kind) return profile;
  }
  return kHanabiProfiles.first;
}

bool hanabiHasProfile(String kind) =>
    kHanabiProfiles.any((p) => p.kind == kind);
