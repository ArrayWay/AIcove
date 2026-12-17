import 'package:flutter/material.dart';

/// 追问/接话层数选择：预设档位 + 自定义输入。
///
/// 群聊和单聊共用一套节奏模型（`GroupSettings`），两边的「层数」语义完全一致，
/// 所以弹窗也共用，避免一处能自定义、另一处只能选档位。
///
/// 服务层上限见 `SingleChatRhythmService._maxFollowUpRounds`（当前 20）。
class RhythmRoundsDialog extends StatefulWidget {
  const RhythmRoundsDialog({
    super.key,
    required this.initial,
    this.title = '追问层数',
    this.maxRounds = 20,
  });

  final int initial;
  final String title;

  /// 上限与服务器 clamp 保持一致，UI 不该给出存进去会被截断的数值。
  final int maxRounds;

  static Future<int?> show(
    BuildContext context, {
    required int initial,
    String title = '追问层数',
    int maxRounds = 20,
  }) {
    return showDialog<int>(
      context: context,
      builder: (_) => RhythmRoundsDialog(
        initial: initial,
        title: title,
        maxRounds: maxRounds,
      ),
    );
  }

  @override
  State<RhythmRoundsDialog> createState() => _RhythmRoundsDialogState();
}

class _RhythmRoundsDialogState extends State<RhythmRoundsDialog> {
  late final TextEditingController _custom = TextEditingController(
    text: '${widget.initial.clamp(1, widget.maxRounds)}',
  );
  String? _error;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _confirm(int value) {
    if (value < 1 || value > widget.maxRounds) {
      setState(() => _error = '请填 1-${widget.maxRounds} 之间的整数');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final i in const [1, 2, 3, 4, 5])
                  ChoiceChip(
                    label: Text('$i 层'),
                    selected: widget.initial == i,
                    onSelected: (_) => _confirm(i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _custom,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: '自定义层数',
                helperText: '范围 1-${widget.maxRounds}，每多一层多消耗一次 token',
                errorText: _error,
                border: const OutlineInputBorder(),
                suffixText: '层',
              ),
              onSubmitted: (v) {
                final parsed = int.tryParse(v.trim());
                if (parsed == null) {
                  setState(() => _error = '请输入整数');
                  return;
                }
                _confirm(parsed);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = int.tryParse(_custom.text.trim());
            if (parsed == null) {
              setState(() => _error = '请输入整数');
              return;
            }
            _confirm(parsed);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}

/// 时间区间选择：预设档位 + 自定义「最小-最大」。
///
/// 存储格式是 `List<int>`：`[min, max]` 表示区间内随机，`[x]` 表示固定值。
/// 调度侧 `_randomFollowUpDelay` / `_randomAutonomousDelay` 直接读这个列表，
/// 所以这里填多少就透传多少，不做二次截断。
class RhythmRangeDialog extends StatefulWidget {
  const RhythmRangeDialog({
    super.key,
    required this.title,
    required this.unit,
    required this.initial,
    required this.presets,
    required this.minAllowed,
    required this.maxAllowed,
    required this.suggestMin,
    required this.suggestMax,
    this.emptyFallback = 2,
  });

  final String title;
  final String unit;
  final List<int> initial;
  final List<List<int>> presets;
  final int minAllowed;
  final int maxAllowed;
  final int suggestMin;
  final int suggestMax;

  /// `initial` 为空（功能刚打开、还没配过）时用的兜底值。
  final int emptyFallback;

  static Future<List<int>?> show(
    BuildContext context, {
    required String title,
    required String unit,
    required List<int> initial,
    required List<List<int>> presets,
    required int minAllowed,
    required int maxAllowed,
    required int suggestMin,
    required int suggestMax,
    int emptyFallback = 2,
  }) {
    return showDialog<List<int>>(
      context: context,
      builder: (_) => RhythmRangeDialog(
        title: title,
        unit: unit,
        initial: initial,
        presets: presets,
        minAllowed: minAllowed,
        maxAllowed: maxAllowed,
        suggestMin: suggestMin,
        suggestMax: suggestMax,
        emptyFallback: emptyFallback,
      ),
    );
  }

  @override
  State<RhythmRangeDialog> createState() => _RhythmRangeDialogState();
}

class _RhythmRangeDialogState extends State<RhythmRangeDialog> {
  late final TextEditingController _min;
  late final TextEditingController _max;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final lo = initial.isNotEmpty ? initial.first : widget.emptyFallback;
    final hi = initial.length > 1 ? initial.last : lo;
    _min = TextEditingController(text: '$lo');
    _max = TextEditingController(text: '$hi');
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  bool _sameAs(List<int> preset) {
    final initial = widget.initial;
    if (initial.isEmpty) return false;
    if (initial.length == 1) {
      return preset.length == 1 && preset.first == initial.first;
    }
    return initial.first == preset.first && initial.last == preset.last;
  }

  void _apply() {
    final lo = int.tryParse(_min.text.trim());
    final hi = int.tryParse(_max.text.trim());
    if (lo == null || hi == null) {
      setState(() => _error = '请填整数');
      return;
    }
    if (lo < widget.minAllowed || lo > widget.maxAllowed) {
      setState(() => _error =
          '范围 ${widget.minAllowed}-${widget.maxAllowed} ${widget.unit}');
      return;
    }
    if (hi < widget.minAllowed || hi > widget.maxAllowed) {
      setState(() => _error =
          '范围 ${widget.minAllowed}-${widget.maxAllowed} ${widget.unit}');
      return;
    }
    if (lo > hi) {
      setState(() => _error = '最小值不能大于最大值');
      return;
    }
    Navigator.of(context).pop(lo == hi ? <int>[lo] : <int>[lo, hi]);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in widget.presets)
                  ChoiceChip(
                    label: Text(
                      preset.length > 1
                          ? '${preset.first}-${preset.last} ${widget.unit}'
                          : '${preset.first} ${widget.unit}',
                    ),
                    selected: _sameAs(preset),
                    onSelected: (_) => Navigator.of(context).pop(preset),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _min,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '最小',
                      suffixText: widget.unit,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('~'),
                ),
                Expanded(
                  child: TextField(
                    controller: _max,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '最大',
                      suffixText: widget.unit,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _error ??
                  '取最小和最大值之间随机，填相同的数就是固定间隔',
              style: _error != null
                  ? TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    )
                  : Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _apply, child: const Text('确定')),
      ],
    );
  }
}

/// 追问间隔的预设档位（秒）。
const List<List<int>> kFollowUpDelayPresets = <List<int>>[
  <int>[2, 5],
  <int>[4, 12],
  <int>[10, 30],
  <int>[30, 90],
];

/// 主动发起话题间隔的预设档位（分钟）。
const List<List<int>> kAutonomousIntervalPresets = <List<int>>[
  <int>[1, 3],
  <int>[2, 8],
  <int>[5, 15],
  <int>[15, 60],
];

/// 层数上限，与 `SingleChatRhythmService._maxFollowUpRounds` 保持一致。
const int kMaxFollowUpRounds = 20;

/// 「接话/追问」弹窗的返回值：同时带回时间区间与层数。
class RhythmFollowUpResult {
  const RhythmFollowUpResult({
    required this.delaySeconds,
    required this.rounds,
  });

  /// 存储格式 `[min, max]` 或 `[x]`。
  final List<int> delaySeconds;
  final int rounds;
}

/// 接话/追问的**合并弹窗**：把「间隔」与「层数」放在同一屏，避免两步弹窗
/// 让用户误以为层数设置漏了。一次「确定」同时写入两个值。
class RhythmFollowUpDialog extends StatefulWidget {
  const RhythmFollowUpDialog({
    super.key,
    required this.delayTitle,
    required this.roundsTitle,
    required this.initialDelay,
    required this.initialRounds,
    required this.delayPresets,
    required this.minAllowed,
    required this.maxAllowed,
    required this.suggestMin,
    required this.suggestMax,
    this.unit = '秒',
    this.maxRounds = kMaxFollowUpRounds,
  });

  final String delayTitle;
  final String roundsTitle;
  final List<int> initialDelay;
  final int initialRounds;
  final List<List<int>> delayPresets;
  final int minAllowed;
  final int maxAllowed;
  final int suggestMin;
  final int suggestMax;
  final String unit;
  final int maxRounds;

  static Future<RhythmFollowUpResult?> show(
    BuildContext context, {
    required String delayTitle,
    required String roundsTitle,
    required List<int> initialDelay,
    required int initialRounds,
    required List<List<int>> delayPresets,
    required int minAllowed,
    required int maxAllowed,
    required int suggestMin,
    required int suggestMax,
    String unit = '秒',
    int maxRounds = kMaxFollowUpRounds,
  }) {
    return showDialog<RhythmFollowUpResult>(
      context: context,
      builder: (_) => RhythmFollowUpDialog(
        delayTitle: delayTitle,
        roundsTitle: roundsTitle,
        initialDelay: initialDelay,
        initialRounds: initialRounds,
        delayPresets: delayPresets,
        minAllowed: minAllowed,
        maxAllowed: maxAllowed,
        suggestMin: suggestMin,
        suggestMax: suggestMax,
        unit: unit,
        maxRounds: maxRounds,
      ),
    );
  }

  @override
  State<RhythmFollowUpDialog> createState() => _RhythmFollowUpDialogState();
}

class _RhythmFollowUpDialogState extends State<RhythmFollowUpDialog> {
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;
  late final TextEditingController _roundsCtrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDelay;
    // 空值时使用「建议区间」而不是把最小/最大都填成同一个兜底值，
    // 避免出现 2 / 2 这种看起来像 bug 的展示。
    final lo = d.isNotEmpty ? d.first : widget.suggestMin;
    final hi = d.length > 1 ? d.last : lo;
    _minCtrl = TextEditingController(text: '$lo');
    _maxCtrl = TextEditingController(text: '$hi');
    final r = widget.initialRounds <= 0 ? 3 : widget.initialRounds;
    final clamped = r.clamp(1, widget.maxRounds);
    _roundsCtrl = TextEditingController(text: '$clamped');
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _roundsCtrl.dispose();
    super.dispose();
  }

  int? get _curMin => int.tryParse(_minCtrl.text.trim());
  int? get _curMax => int.tryParse(_maxCtrl.text.trim());
  int? get _curRounds => int.tryParse(_roundsCtrl.text.trim());

  void _prefillRange(List<int> preset) {
    setState(() {
      _minCtrl.text = '${preset.first}';
      _maxCtrl.text = '${preset.last}';
      _error = null;
    });
  }

  void _prefillRounds(int r) {
    setState(() {
      _roundsCtrl.text = '$r';
      _error = null;
    });
  }

  void _apply() {
    final lo = _curMin;
    final hi = _curMax;
    final rounds = _curRounds;
    String? err;
    if (lo == null || hi == null) {
      err = '间隔请填整数';
    } else if (lo < widget.minAllowed ||
        hi > widget.maxAllowed ||
        lo > widget.maxAllowed ||
        hi < widget.minAllowed) {
      err = '间隔范围 ${widget.minAllowed}-${widget.maxAllowed} ${widget.unit}';
    } else if (lo > hi) {
      err = '间隔最小值不能大于最大值';
    } else if (rounds == null) {
      err = '层数请填整数';
    } else if (rounds < 1 || rounds > widget.maxRounds) {
      err = '层数范围 1-${widget.maxRounds}';
    }
    // 这里把 null 检查并进来，既做兜底，也让流分析把 lo/hi/rounds 提升为非空。
    if (err != null || lo == null || hi == null || rounds == null) {
      setState(() => _error = err ?? '输入有误');
      return;
    }
    Navigator.of(context).pop(
      RhythmFollowUpResult(
        delaySeconds: lo == hi ? <int>[lo] : <int>[lo, hi],
        rounds: rounds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final curMin = _curMin;
    final curMax = _curMax;
    final curRounds = _curRounds;
    return AlertDialog(
      title: Text(widget.delayTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('间隔', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final preset in widget.delayPresets)
                  ChoiceChip(
                    label: Text(_presetLabel(preset)),
                    selected: curMin == preset.first && curMax == preset.last,
                    onSelected: (_) => _prefillRange(preset),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '最小',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('~'),
                ),
                Expanded(
                  child: TextField(
                    controller: _maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '最大',
                      isDense: true,
                      suffixText: widget.unit,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '范围 ${widget.minAllowed}-${widget.maxAllowed} ${widget.unit}（最小=最大 表示固定值）',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 28),
            Text(widget.roundsTitle, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (var i = 1; i <= 5; i++)
                  ChoiceChip(
                    label: Text('$i 层'),
                    selected: curRounds == i,
                    onSelected: (_) => _prefillRounds(i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _roundsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '自定义层数',
                isDense: true,
                suffixText: '层',
                helperText: '范围 1-${widget.maxRounds}，每多一层多消耗一次 token',
                border: const OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _apply,
          child: const Text('确定'),
        ),
      ],
    );
  }

  String _presetLabel(List<int> preset) {
    if (preset.length < 2 || preset.first == preset.last) {
      return '${preset.first} ${widget.unit}';
    }
    return '${preset.first}-${preset.last} ${widget.unit}';
  }
}
