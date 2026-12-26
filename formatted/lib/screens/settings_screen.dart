import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../heroes.dart';

import '../services/app_state.dart';
import '../services/speech.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'hero_pick_screen.dart';

const String buildNumber = String.fromEnvironment('BUILD_NUMBER', defaultValue: 'dev');

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<bool?> _voice = Speech.japaneseVoiceInstalled();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = AppState.instance;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Row(
                children: [
                  const BackSquare(),
                  const SizedBox(width: 10),
                  Text(context.tr('Settings', '設定'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 22),
              SectionLabel(context.tr('Leading the way', '帶路的人')),
              Panel(
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  leading: ClipOval(
                    child: Container(
                      color: HeroInfo.lead.tint(context),
                      child: HeroPortrait(hero: HeroInfo.lead, mood: Mood.happy, width: 52, height: 52),
                    ),
                  ),
                  title: Text('${HeroInfo.lead.name(context)} · ${HeroInfo.lead.role(context)}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      context.tr('${HeroInfo.partner.name(context)} travels along and cheers you on',
                          '${HeroInfo.partner.name(context)}同行，為你加油'),
                      style: TextStyle(fontSize: 12, color: c.muted)),
                  trailing:
                      Text(context.tr('Change', '更換'), style: TextStyle(fontWeight: FontWeight.w700, color: c.gold)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HeroPickScreen(fromSettings: true)),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              // Both names stay in their own language so either reader can find it.
              const SectionLabel('Language · 語言'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'system', label: Text(context.tr('System', '跟隨系統'))),
                    const ButtonSegment(value: 'en', label: Text('English')),
                    const ButtonSegment(value: 'zh', label: Text('繁體中文')),
                  ],
                  selected: {state.language},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => state.setLanguage(s.first),
                ),
              ),
              const SizedBox(height: 22),
              SectionLabel(context.tr('Appearance', '外觀')),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(value: ThemeMode.system, label: Text(context.tr('System', '跟隨系統'))),
                    ButtonSegment(value: ThemeMode.light, label: Text(context.tr('Day', '日間'))),
                    ButtonSegment(value: ThemeMode.dark, label: Text(context.tr('Night', '夜間'))),
                  ],
                  selected: {state.themeMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => state.setThemeMode(s.first),
                ),
              ),
              const SizedBox(height: 6),
              Text(context.tr("System follows your phone's light or dark setting", '「跟隨系統」會依照手機的淺色或深色設定'),
                  style: TextStyle(fontSize: 12, color: c.muted)),
              const SizedBox(height: 22),
              SectionLabel(context.tr('Sound', '聲音')),
              Panel(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
                  title: Text(context.tr('Play sound when a card flips', '翻牌時播放聲音'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  subtitle: Text(context.tr('Turn off for quiet places', '在安靜的地方可以關掉'),
                      style: TextStyle(fontSize: 12, color: c.muted)),
                  value: state.autoPlay,
                  onChanged: state.setAutoPlay,
                ),
              ),
              const SizedBox(height: 22),
              SectionLabel(context.tr('Offline voice', '離線語音')),
              Panel(
                child: FutureBuilder<bool?>(
                  future: _voice,
                  builder: (context, snap) {
                    final installed = snap.data;
                    final status = snap.connectionState != ConnectionState.done
                        ? context.tr('Checking…', '檢查中…')
                        : installed == true
                            ? context.tr('Installed', '已安裝')
                            : installed == false
                                ? context.tr('Not installed', '未安裝')
                                : context.tr('Could not check', '無法檢查');
                    final color = installed == true ? c.green : c.amber;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(context.tr('Japanese voice', '日語語音'),
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                            ),
                            Text(status, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          Speech.voiceCredit != null
                              ? context.tr(
                                  'Kana and example words use built-in recordings and always work offline. '
                                      'The phone voice is only a backup for words without a recording.',
                                  '假名和例詞使用內建錄音，離線也能播放。手機語音只在沒有錄音時備用。')
                              : installed == true
                                  ? context.tr(
                                      'Sounds will work without internet. Test it in airplane mode to be sure.',
                                      '沒有網路也能播放。可以開飛航模式測試看看。')
                                  : context.tr(
                                      'Sounds use your phone\'s text-to-speech. Open Android Settings, search for '
                                          '"text-to-speech", and install the Japanese voice for the speech engine.',
                                      '聲音使用手機的文字轉語音。請到 Android 設定搜尋「文字轉語音」，為語音引擎安裝日語語音。'),
                          style: TextStyle(fontSize: 13, color: c.muted),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => Speech.speak('おちゃ'),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: Text(context.tr('Test: おちゃ', '測試：おちゃ')),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => setState(() => _voice = Speech.japaneseVoiceInstalled()),
                              child: Text(context.tr('Check again', '重新檢查')),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              SectionLabel(context.tr('Credits', '致謝')),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _CreditRow(
                      name: 'Klee One',
                      what: context.tr('Font for the kana cards · Fontworks', '假名卡片字型 · Fontworks'),
                      license: 'SIL Open Font License 1.1',
                      first: true,
                    ),
                    _CreditRow(
                      name: 'Noto Sans TC',
                      what: context.tr('App font · Adobe and Google', '介面字型 · Adobe 與 Google'),
                      license: 'SIL Open Font License 1.1',
                    ),
                    if (Speech.voiceCredit != null)
                      _CreditRow(
                        name: Speech.voiceCredit!,
                        what: context.tr('Voice for the kana and example words · VOICEVOX', '假名與例詞的語音 · VOICEVOX'),
                        license:
                            context.tr('Used under the VOICEVOX and No.7 terms of use', '依 VOICEVOX 與 No.7 使用條款使用'),
                      )
                    else
                      _CreditRow(
                        name: context.tr('Sounds', '聲音'),
                        what: context.tr("Your phone's Japanese text-to-speech voice", '手機的日語文字轉語音'),
                        license: context.tr('Provided by your phone', '由手機提供'),
                      ),
                    _CreditRow(
                      name: context.tr('Finn, Mira, landscape and item art', '芬恩、米拉、風景與物品插圖'),
                      what: context.tr('From Mergelore', '出自《合成傳說》'),
                      license: '© Barehand',
                    ),
                    ListTile(
                      shape: Border(top: BorderSide(color: c.line)),
                      title: Text(context.tr('Open-source licenses', '開放原始碼授權'),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: context.tr(appNameEn, appNameZh),
                        applicationVersion: 'Build $buildNumber',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Material(
                color: c.inverse,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: c.plateRim, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => launchUrl(Uri.parse(studioUrl), mode: LaunchMode.externalApplication),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr('Made by Barehand', '由 Barehand 製作'),
                                  style: TextStyle(fontSize: 12, color: c.onInverseMuted)),
                              Text(context.tr('From the world of Mergelore', '來自《合成傳說》的世界'),
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.onInverse)),
                              Text('barehandsgame.com', style: TextStyle(fontSize: 12, color: Plate.gold)),
                            ],
                          ),
                        ),
                        Icon(Icons.open_in_new_rounded, color: c.onInverse),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                  child: Text('${context.tr(appNameEn, appNameZh)} · build $buildNumber',
                      style: TextStyle(fontSize: 12, color: c.muted))),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreditRow extends StatelessWidget {
  const _CreditRow({required this.name, required this.what, required this.license, this.first = false});

  final String name;
  final String what;
  final String license;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          Text(what, style: TextStyle(fontSize: 12, color: c.muted)),
          Text(license, style: TextStyle(fontSize: 12, color: c.blue)),
        ],
      ),
    );
  }
}
