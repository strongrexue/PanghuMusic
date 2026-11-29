import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/prompt/prompt_tokenizer.dart';
import 'package:panghu_music/features/folia/prompt/prompt_vocab_data.dart';
import 'package:panghu_music/features/folia/prompt/prompt_segments_data.dart';

void main() {
  group('prompt vocab data', () {
    test('counts match blueprint (421 vocab / 673 segments)', () {
      expect(kPromptVocabById.length, 421);
      expect(kPromptVocabByText.length, 421);
      expect(kPromptVocabIds.length, 421);
      expect(kPromptSegments.length, 673);
    });

    test('samples map to real ids from blueprint', () {
      expect(kPromptVocabById[1102], '认为');
      expect(kPromptVocabById[1233], '设计');
      expect(kPromptVocabById[1356], '大家');
      expect(kPromptVocabById[29800], '干线');
      expect(kPromptVocabByText['认为'], 1102);
      expect(kPromptVocabByText['干线'], 29800);
    });
  });

  group('segmentPromptChinese (longest match)', () {
    test('matches dictionary longest token', () {
      expect(segmentPromptChinese('认为'), ['认为']);
      expect(segmentPromptChinese('大家好'), ['大家', '好']);
      expect(segmentPromptChinese('为人类'), ['为人类']);
      expect(segmentPromptChinese('读书人'), ['读书人']);
      expect(segmentPromptChinese('西游记'), ['西游记']);
      expect(segmentPromptChinese('两大类'), ['两大类']);
    });

    test('unmatched CJK falls back to single char', () {
      // 单字不在词典 -> 逐字
      expect(segmentPromptChinese('_fast'), isNotEmpty);
      expect(segmentPromptChinese('龘靐'), ['龘', '靐']);
    });

    test('spaces and ASCII behave like blueprint', () {
      expect(segmentPromptChinese('hello world'), ['hello', ' ', 'world']);
      expect(segmentPromptChinese("don't stop"), ["don't", ' ', 'stop']);
      expect(segmentPromptChinese('ABC123'), ['ABC123']);
      expect(segmentPromptChinese('A-B'), ['A-B']);
    });
  });

  group('promptTokenId', () {
    test('exact vocab hit uses real id', () {
      expect(promptTokenId('认为'), 1102);
      expect(promptTokenId('干线'), 29800);
      expect(promptTokenId(' 设计 '), 1233);
    });

    test('unknown word uses deterministic FNV-1a fallback in [5,29999]', () {
      final a = promptTokenId('unknownword');
      final b = promptTokenId('unknownword');
      expect(a, b);
      expect(a, greaterThanOrEqualTo(5));
      expect(a, lessThanOrEqualTo(29999));
      expect(a, 4779); // FNV-1a("unknownword") % 29995 + 5
      expect(promptTokenId('hello'), 4403);
      expect(promptTokenId('xyz'), 5168);
    });

    test('blank maps to 5', () {
      expect(promptTokenId(''), 5);
      expect(promptTokenId('   '), 5);
    });
  });

  group('promptVocabText', () {
    test('reverse lookup', () {
      expect(promptVocabText(1102), '认为');
      expect(promptVocabText(29800), '干线');
      expect(promptVocabText(999999), isNull);
    });
  });
}
