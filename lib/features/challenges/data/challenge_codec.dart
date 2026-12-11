import 'dart:convert';

class ChallengeData {
  const ChallengeData({required this.answers, this.questionIds = const []});

  final List<int> answers;
  final List<String> questionIds;
}

class ChallengeCodec {
  static const _prefix = 'MM1-';
  static const _maxCodeLength = 8192;

  /// Base64URL is transport encoding, NOT encryption. Never put private data in it.
  static String encode(List<int> answers, {List<String>? questionIds}) {
    if (!const [7, 14, 28].contains(answers.length) ||
        answers.any((answer) => answer < 0 || answer > 3)) {
      throw ArgumentError('Challenge answers must contain 7, 14, or 28 valid choices.');
    }
    if (questionIds != null &&
        (questionIds.length != answers.length ||
            questionIds.any((id) => id.trim().isEmpty || id.length > 96) ||
            questionIds.toSet().length != questionIds.length)) {
      throw ArgumentError('Question IDs must be unique, non-empty, and match the answer count.');
    }
    final payload = jsonEncode({'v': 1, 'a': answers, if (questionIds != null) 'q': questionIds});
    return '$_prefix${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}';
  }

  static ChallengeData decode(String raw, {int? expectedQuestions}) {
    final code = raw.trim();
    if (code.length > _maxCodeLength) {
      throw const FormatException('This challenge code is too long.');
    }
    if (!code.startsWith(_prefix)) {
      throw const FormatException('This does not look like a MINDMATCH code.');
    }

    try {
      final encoded = code.substring(_prefix.length);
      if (encoded.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (decoded is! Map<String, dynamic> || decoded['v'] != 1) {
        throw const FormatException('This challenge version is not supported.');
      }
      final rawAnswers = decoded['a'];
      if (rawAnswers is! List || !const [7, 14, 28].contains(rawAnswers.length) || (expectedQuestions != null && rawAnswers.length != expectedQuestions)) {
        throw const FormatException('This challenge has an invalid answer set.');
      }
      final answers = rawAnswers.map((value) {
        if (value is! int || value < 0 || value > 3) {
          throw const FormatException('This challenge contains an invalid answer.');
        }
        return value;
      }).toList(growable: false);
      final rawIds = decoded['q'];
      final questionIds = rawIds == null
          ? <String>[]
          : rawIds is List &&
                  rawIds.length == answers.length &&
                  rawIds.every((id) =>
                      id is String && id.trim().isNotEmpty && id.length <= 96) &&
                  rawIds.toSet().length == rawIds.length
              ? rawIds.cast<String>()
              : throw const FormatException('This challenge contains invalid or duplicate question IDs.');
      return ChallengeData(
        answers: List<int>.unmodifiable(answers),
        questionIds: List<String>.unmodifiable(questionIds),
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The challenge code is damaged or incomplete.');
    }
  }
}

int calculateMatchPercent(List<int> first, List<int> second) {
  if (first.isEmpty || first.length != second.length) {
    throw ArgumentError('Answer sets must have the same non-zero length.');
  }
  final matches = List<int>.generate(first.length, (index) => index)
      .where((index) => first[index] == second[index])
      .length;
  return ((matches / first.length) * 100).round();
}
).hasMatch(encoded)) {
        throw const FormatException('The challenge code contains invalid characters.');
      }
      final normalized = base64Url.normalize(encoded);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (decoded is! Map<String, dynamic> || decoded['v'] != 1) {
        throw const FormatException('This challenge version is not supported.');
      }
      final rawAnswers = decoded['a'];
      if (rawAnswers is! List || !const [7, 14, 28].contains(rawAnswers.length) || (expectedQuestions != null && rawAnswers.length != expectedQuestions)) {
        throw const FormatException('This challenge has an invalid answer set.');
      }
      final answers = rawAnswers.map((value) {
        if (value is! int || value < 0 || value > 3) {
          throw const FormatException('This challenge contains an invalid answer.');
        }
        return value;
      }).toList(growable: false);
      final rawIds = decoded['q'];
      final questionIds = rawIds == null ? <String>[] : rawIds is List && rawIds.length == answers.length && rawIds.every((id) => id is String && id.isNotEmpty) ? rawIds.cast<String>() : throw const FormatException('This challenge contains invalid question IDs.');
      return ChallengeData(answers: answers, questionIds: List<String>.unmodifiable(questionIds));
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The challenge code is damaged or incomplete.');
    }
  }
}

int calculateMatchPercent(List<int> first, List<int> second) {
  if (first.isEmpty || first.length != second.length) {
    throw ArgumentError('Answer sets must have the same non-zero length.');
  }
  final matches = List<int>.generate(first.length, (index) => index)
      .where((index) => first[index] == second[index])
      .length;
  return ((matches / first.length) * 100).round();
}
