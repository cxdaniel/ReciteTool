import 'dart:math';

import 'package:flutter/material.dart';
import 'package:pinyin/pinyin.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class ReciteProvider extends ChangeNotifier {
  bool isLoading = false;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _recognizedText = '';
  String _statusText = '点击麦克风开始说话';
  String _existMatched = '';
  String _prefectMatched = '';
  // Getters
  String get recognizedText => _recognizedText;
  String get statusText => _statusText;
  bool get isListening => _isListening;
  String originalTarget = '';
  List<bool> matchedIndices = [];

  set recognizedText(String text) {
    // 移除标点符号后再进行比对
    final cleanTarget = removePunctuation(originalTarget);
    final cleanRecognized = _existMatched + removePunctuation(text);
    // 计算匹配位置（允许有限回溯的浮动匹配）
    debugPrint(cleanRecognized);
    matchedIndices = _calculateMatched(cleanTarget, cleanRecognized);
    _recognizedText = text;
    notifyListeners();
  }

  /// 初始化语音识别
  Future<void> initSpeech(String text) async {
    originalTarget = text;
    bool available = await _speech.initialize(
      onStatus: (status) {
        switch (status) {
          case 'listening':
            _isListening = true;
            break;
          case 'done':
            _isListening = false;
            break;
          default:
        }
        _statusText = '状态: $status';
        notifyListeners();
      },
      onError: (error) {
        _statusText = '错误: $error';
        notifyListeners();
      },
    );
    if (available) {
      _statusText = '语音识别已就绪';
    } else {
      _statusText = '无法初始化语音识别';
    }
    notifyListeners();
  }

  /// 开始监听
  void startListening() async {
    if (!_isListening) {
      _recognizedText = '';
      _existMatched = _prefectMatched;
      await _speech.listen(
        onResult: (result) {
          recognizedText = result.recognizedWords;
        },
        localeId: 'zh_CN', // 中文识别
        listenFor: const Duration(seconds: 120), // 最长监听时间
        pauseFor: const Duration(seconds: 10), // 停顿超时
        listenOptions: stt.SpeechListenOptions(partialResults: true),
      );
    }
  }

  /// 停止监听
  void stopListening() {
    if (_isListening) {
      _speech.stop();
    }
  }

  /// 清除录音识别文本
  void clearRecognizedText() {
    _recognizedText = '';
  }

  /// 计算匹配的目标字符索引（允许有限回溯的浮动匹配算法）
  List<bool> _calculateMatched(String target, String recognized) {
    if (target.isEmpty || recognized.isEmpty) {
      return List.filled(target.length, false);
    }
    // 存储匹配状态
    List<bool> matched = List.filled(target.length, false);
    // 记录目标文本中已匹配的最新位置
    int lastMatchedIndex = 0;
    int perfactMatchedIndex = 0;
    // 允许的最大超前匹配距离
    const maxLookAhead = 10;
    // 循环的区间
    int start = perfactMatchedIndex;
    int end = maxLookAhead;
    // 遍历识别文本
    for (int tarIdx = start; tarIdx < end; tarIdx++) {
      start = perfactMatchedIndex;
      end = min(lastMatchedIndex + maxLookAhead + 1, target.length);
      for (int recIdx = 0; recIdx < recognized.length; recIdx++) {
        // if (!matched[tarIdx] && target[tarIdx] == recognized[recIdx]) {
        if (!matched[tarIdx] &&
            isSamePronunciation(target[tarIdx], recognized[recIdx])) {
          matched[tarIdx] = true;
          if (perfactMatchedIndex == tarIdx) perfactMatchedIndex++;
          lastMatchedIndex = tarIdx;
          recognized =
              recognized.substring(0, recIdx) +
              recognized.substring(recIdx + 1);
          break;
        }
      }
      // debugPrint('✅ perface:${target.substring(0, perfactMatchedIndex)}');
      // debugPrint(' 👉 target:${target.substring(start, end)}');
      // debugPrint(' 🎧 recogn:$recognized');
    }
    _prefectMatched = target.substring(0, perfactMatchedIndex);
    return matched;
  }

  /// 计算匹配分数
  double computeScore() {
    final cleanTarget = removePunctuation(originalTarget);
    if (cleanTarget.isEmpty) return 0.0;
    return _prefectMatched.length / cleanTarget.length;
  }
}

// Static Method//
/// 只保留字母和数字（过滤标点、空格、换行等所有非字母数字字符）
String removePunctuation(String text) {
  final regex = RegExp(r'[^\p{L}\p{N}]', unicode: true);
  return text.replaceAll(regex, '');
}

/// 判断两个汉字读音是否相同
bool isSamePronunciation(String char1, String char2) {
  if (char1.length != 1 || char2.length != 1) return false;
  String pinyin1 = PinyinHelper.getPinyin(char1);
  String pinyin2 = PinyinHelper.getPinyin(char2);
  return pinyin1 == pinyin2;
}
