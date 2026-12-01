import 'blank_stage.dart';
import 'cadenza_stage.dart';
import 'cappella_stage.dart';
import 'classic_stage.dart';
import 'claddagh_stage.dart';
import 'diorama_stage.dart';
import 'folia_common_background.dart';
import 'folia_latent_background.dart';
import 'folia_stage_registry.dart';
import 'fume_stage.dart';
import 'hanabi_stage.dart';
import 'kinetic_stage.dart';
import 'lumiere_stage.dart';
import 'machi_stage.dart';
import 'metaphor_stage.dart';
import 'monet_stage.dart';
import 'monet_stage_background.dart';
import 'nebbia_stage.dart';
import 'partita_stage.dart';
import 'pendolo_stage.dart';
import 'prompt_stage.dart';
import 'sonnet_stage.dart';
import 'still_stage.dart';
import 'tempera_stage.dart';
import 'tilt_stage.dart';

/// Registers the sonnet (商籁) stage style: id 'sonnet', display
/// label '商籁' — both verified against the Folia source
/// (src/components/visualizer/sonnet/entry.tsx: mode 'sonnet',
/// labelFallback '商籁'; src/i18n/locales/zh-CN.ts
/// "visualizerSonnet": "商籁").
FoliaStageStyle sonnetStageStyle() => FoliaStageStyle(
  id: 'sonnet',
  label: '商籁',
  builder: (context, stage) => SonnetStageWidget(stage: stage),
);

/// Registers every built-in folia style and background. Called once
/// at startup from main.dart, before runApp. The background is
/// Folia's built-in 'common' (通用) — the dark cover-derived base +
/// geometric layer the folia stage sits on.
void registerFoliaStyles([FoliaStageRegistry? registry]) {
  final target = registry ?? foliaStageRegistry;
  target.register(sonnetStageStyle());
  target.register(classicStageStyle());
  target.register(stillStageStyle());
  target.register(tiltStageStyle());
  target.register(partitaStageStyle());
  target.register(promptStageStyle());
  target.register(fumeStageStyle());
  // B-group styles (from easy to hard). Orders follow the blueprint entry.tsx.
  target.register(cadenzaStageStyle());
  target.register(claddaghStageStyle());
  target.register(cappellaStageStyle());
  target.register(monetStageStyle());
  target.register(hanabiStageStyle());
  target.register(temperaStageStyle());
  target.register(lumiereStageStyle());
  target.register(metaphorStageStyle());
  target.register(pendoloStageStyle());
  target.register(dioramaStageStyle());
  target.register(nebbiaStageStyle());
  target.register(machiStageStyle());
  target.register(kineticStageStyle());
  // 'blank' has blueprint order=900 — always last in the picker.
  target.register(blankStageStyle());
  target.registerBackground(commonStageBackground());
  target.registerBackground(monetStageBackground());
  target.registerBackground(latentStageBackground());
}
