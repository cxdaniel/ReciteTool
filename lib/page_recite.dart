import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:recite_tool/providers/recite_provider.dart';

class RecitePage extends StatefulWidget {
  const RecitePage({super.key});

  @override
  State<RecitePage> createState() => _RecitePageState();
}

class _RecitePageState extends State<RecitePage> {
  bool showHit = true;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra as String;
    return ChangeNotifierProvider(
      create: (ctx) => ReciteProvider()..initSpeech(extra),
      child: Consumer<ReciteProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              title: const Text('Recite Page'),
            ),
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    Text(
                      provider.statusText,
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    buildDiffText(target: extra, provider: provider),
                  ],
                ),
              ),
            ),
            floatingActionButton: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Text(
                  'Score:${(provider.computeScore() * 100).toStringAsFixed(2)}',
                ),
                GestureDetector(
                  onTapDown: (_) {
                    setState(() {
                      showHit = true;
                    });
                  },
                  onTapUp: (_) {
                    setState(() {
                      showHit = false;
                    });
                  },
                  onTapCancel: () {
                    setState(() {
                      showHit = false;
                    });
                  },
                  child: FloatingActionButton(
                    heroTag: 'showOriginalBtn',
                    onPressed: () {},
                    child: Icon(Icons.visibility),
                  ),
                ),
                FloatingActionButton(
                  onPressed: provider.isListening
                      ? provider.stopListening
                      : () {
                          provider.startListening();
                        },
                  tooltip: 'Recording',
                  backgroundColor: provider.isListening
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    provider.isListening
                        ? Icons.mic_off_rounded
                        : Icons.mic_outlined,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 构建差异文本
  Widget buildDiffText({
    required String target,
    required ReciteProvider provider,
  }) {
    // 构建文本片段列表
    return RichText(
      text: TextSpan(
        children: _buildDiffTextSpans(target, provider.matchedIndices),
      ),
    );
  }

  /// 差异文本列表
  List<TextSpan> _buildDiffTextSpans(
    String originalTarget,
    List<bool> matchedIndices,
  ) {
    final fontSize = 32.0;
    List<TextSpan> textSpans = [];
    int cleanTargetPos = 0; // 干净目标文本的当前位置
    // 遍历原始目标文本的每个字符
    for (int i = 0; i < originalTarget.length; i++) {
      String currentChar = originalTarget[i];
      // 处理标点符号：直接添加并保持原样式
      if (removePunctuation(currentChar).isEmpty) {
        textSpans.add(
          TextSpan(
            text: currentChar,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: fontSize,
              fontWeight: FontWeight.w300,
            ),
          ),
        );
        continue;
      }
      // 确保不会越界
      if (cleanTargetPos >= matchedIndices.length) {
        break;
      }
      // 根据匹配状态设置样式
      final isMatched = matchedIndices[cleanTargetPos];
      final style = isMatched
          ? TextStyle(
              fontSize: fontSize,
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            )
          : TextStyle(
              fontSize: fontSize,
              color: Theme.of(context).colorScheme.onSecondaryFixedVariant,
              fontWeight: FontWeight.w300,
            );

      final text = (isMatched || showHit) ? currentChar : '*';

      textSpans.add(TextSpan(text: text, style: style));
      cleanTargetPos++;
    }
    return textSpans;
  }
}
