import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../../core/storage/app_data_directory.dart';
import '../../../../ui/theme/tokens.dart';
import '../../../../ui/shared/widgets/index.dart';

/// 数据存放位置：数据库、语音、图片、日志这些大文件的文件夹。
///
/// 默认放在程序旁边的 `data`，整个程序目录可以直接拷走或挪盘。改变位置只写
/// 设置文件，真正的搬迁发生在下次启动，那时还没有任何文件被打开。
class DataDirectoryPage extends StatefulWidget {
  const DataDirectoryPage({super.key});

  @override
  State<DataDirectoryPage> createState() => _DataDirectoryPageState();
}

class _DataDirectoryPageState extends State<DataDirectoryPage> {
  String? _current;
  String? _picked;
  String? _defaultPath;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final current = await appDataDirectory();
    final config = await AppDataMigration.dataDirectoryConfig();
    final settings = await config?.load() ?? const DataDirectorySettings();
    if (!mounted) return;
    setState(() {
      _current = current.path;
      _picked = settings.target;
      _defaultPath = AppDataMigration.portableDataDirectory()?.path;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final defaultPath = _defaultPath;
    return MoePageScaffold(
      extendBodyBehindAppBar: true,
      appBar: const MoeAppBar(title: '数据存放位置', showBackButton: true),
      body: _loading
          ? const Center(child: MoeLoadingIndicator())
          : MoeSettingsContent(
              child: ListView(
                padding: moeUnderBarPadding(
                  context,
                  MoeSettingsLayout.verticalListPadding,
                ),
                children: [
                  MoeSettingsGroup(
                    title: '当前文件夹',
                    children: [
                      MoeSettingsRow(
                        key: const ValueKey('data_directory_current'),
                        label: _picked == null ? '默认位置' : '自定义位置',
                        subtitle: _current,
                        trailingType: MoeSettingsRowTrailing.none,
                      ),
                    ],
                  ),
                  MoeSettingsGroup(
                    title: '修改',
                    children: [
                      MoeSettingsRow(
                        key: const ValueKey('data_directory_pick'),
                        label: '更改文件夹',
                        subtitle: '选一个文件夹放数据',
                        onTap: _pick,
                      ),
                      if (_picked != null)
                        MoeSettingsRow(
                          key: const ValueKey('data_directory_reset'),
                          label: '恢复默认位置',
                          subtitle: defaultPath == null
                              ? '程序旁边的 data 文件夹'
                              : '回到 $defaultPath',
                          trailingType: MoeSettingsRowTrailing.none,
                          onTap: () => _apply(null),
                        ),
                    ],
                  ),
                  const _Hint(
                    '数据库、语音、图片、日志都放在这个文件夹里；聊天记录里的图片和语音'
                    '记的是绝对路径，所以改动位置时会把它们一起搬走并改正记录。\n\n'
                    '换盘或换文件夹要复制几万个文件，需要一些时间，中途别关窗口。'
                    '搬迁在下次启动应用时进行。',
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pick() async {
    final picked = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择数据存放文件夹',
    );
    if (picked == null || !mounted) return;
    final problem = _check(picked);
    if (problem != null) {
      MoeToast.error(context, problem);
      return;
    }
    await _apply(picked);
  }

  /// A folder that contains, or sits inside, the current data directory would
  /// make the move copy itself, so both are refused.
  String? _check(String picked) {
    final current = _current;
    if (current == null) return null;
    if (p.equals(picked, current)) return '这就是现在用的文件夹';
    if (p.isWithin(current, picked)) return '不能选当前数据文件夹里面的文件夹';
    if (p.isWithin(picked, current)) return '不能选当前数据文件夹的上一层';
    return null;
  }

  Future<void> _apply(String? target) async {
    final current = _current;
    if (current == null) return;
    final config = await AppDataMigration.dataDirectoryConfig();
    if (config == null) return;
    final where = target ?? _defaultPath;
    if (where != null && p.equals(where, current)) {
      if (mounted) MoeToast.info(context, '数据已经在这里了');
      return;
    }
    if (!mounted) return;
    final confirmed = await showMeoTalkConfirm(
      context: context,
      title: target == null ? '恢复默认位置' : '更改数据文件夹',
      message:
          '数据会搬到\n$where\n\n'
          '下次启动应用时搬，聊天记录、语音、图片都会跟过去。',
      cancelText: '取消',
      confirmText: '保存',
    );
    if (confirmed != true) return;
    await config.save(target: target, current: current);
    if (!mounted) return;
    await _load();
    if (!mounted) return;
    MoeToast.success(context, '已保存，重启应用后完成搬迁');
  }
}

/// 说明文字：与设置分组同一套配色。
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: context.moeColors.muted,
        ),
      ),
    );
  }
}
